import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart' as crypto;
import 'package:http/http.dart' as http;

import 'model_catalog.dart';
import 'model_store.dart';

/// Reports download progress: bytes on disk so far and the expected total.
typedef DownloadProgress = void Function(int receivedBytes, int totalBytes);

/// Hashes a file and returns the lowercase hex SHA-256.
typedef FileHasher = Future<String> Function(String path);

/// A download failure whose [message] is written for the user.
class ModelDownloadException implements Exception {
  const ModelDownloadException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thrown by [ModelDownloader.download] when its token is cancelled.
class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => 'Download cancelled.';
}

/// Lets the UI stop a running download.
class DownloadCancelToken {
  bool _cancelled = false;
  void Function()? _onCancel;

  bool get isCancelled => _cancelled;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _onCancel?.call();
  }
}

/// SHA-256 of the file at [path], computed on a background isolate so a
/// multi-gigabyte model does not freeze the UI.
Future<String> sha256OfFile(String path) => Isolate.run(() async {
      final digest = await crypto.sha256.bind(File(path).openRead()).first;
      return digest.toString();
    });

/// Downloads curated GGUF files into the [ModelStore].
///
/// Downloads resume: bytes already in `<name>.part` are kept and only the
/// rest is requested with an HTTP range. A finished file is checked against
/// the catalog size and SHA-256 before it replaces the `.part` file.
class ModelDownloader {
  ModelDownloader({
    required ModelStore store,
    http.Client? client,
    FileHasher? hasher,
    this.connectTimeout = const Duration(seconds: 30),
    this.stallTimeout = const Duration(seconds: 60),
  })  : _store = store,
        _client = client,
        _hasher = hasher ?? sha256OfFile;

  final ModelStore _store;
  final http.Client? _client;
  final FileHasher _hasher;

  /// Limit for the server to start answering.
  final Duration connectTimeout;

  /// Limit for a gap between two chunks of data.
  final Duration stallTimeout;

  /// Downloads [model] and returns it from the library. Calls [onProgress]
  /// as bytes arrive. Throws [DownloadCancelledException] when [cancelToken]
  /// is cancelled (the partial file is kept for resuming) and
  /// [ModelDownloadException] for other failures.
  Future<StoredModel> download(
    CuratedModel model, {
    DownloadProgress? onProgress,
    DownloadCancelToken? cancelToken,
  }) async {
    final path = await _store.pathFor(model.fileName);
    final target = File(path);
    if (await target.exists() && await target.length() == model.sizeBytes) {
      return _stored(model, path);
    }

    final part = File('$path${ModelStore.partSuffix}');
    var offset = await part.exists() ? await part.length() : 0;
    if (offset > model.sizeBytes) {
      await part.delete();
      offset = 0;
    }

    if (offset < model.sizeBytes) {
      final client = _client ?? http.Client();
      try {
        await _fetch(model, part, offset, client, onProgress, cancelToken,
            retryFromStart: true);
      } finally {
        if (_client == null) client.close();
      }
    } else {
      onProgress?.call(offset, model.sizeBytes);
    }

    await _verify(model, part);
    await part.rename(path);
    return _stored(model, path);
  }

  Future<void> _fetch(
    CuratedModel model,
    File part,
    int offset,
    http.Client client,
    DownloadProgress? onProgress,
    DownloadCancelToken? cancelToken, {
    required bool retryFromStart,
  }) async {
    if (cancelToken?.isCancelled ?? false) {
      throw const DownloadCancelledException();
    }

    final request = http.Request('GET', model.downloadUrl);
    if (offset > 0) request.headers['Range'] = 'bytes=$offset-';

    final http.StreamedResponse response;
    try {
      response = await client.send(request).timeout(connectTimeout);
    } on TimeoutException {
      throw const ModelDownloadException(
          'The download server did not answer. Check your connection and try again.');
    } on SocketException {
      throw _interrupted;
    } on http.ClientException {
      throw _interrupted;
    }

    var append = false;
    switch (response.statusCode) {
      case 206:
        append = true;
      case 200:
        // The server ignored the range: start the file over.
        offset = 0;
      case 416 when retryFromStart:
        // The partial file no longer matches the remote one.
        await _drain(response);
        if (await part.exists()) await part.delete();
        return _fetch(model, part, 0, client, onProgress, cancelToken,
            retryFromStart: false);
      default:
        await _drain(response);
        throw ModelDownloadException(
            'The download failed (HTTP ${response.statusCode}). Try again later.');
    }

    if (cancelToken?.isCancelled ?? false) {
      await response.stream.listen(null).cancel();
      throw const DownloadCancelledException();
    }

    final sink =
        part.openWrite(mode: append ? FileMode.append : FileMode.write);
    var received = offset;
    onProgress?.call(received, model.sizeBytes);

    final done = Completer<void>();
    final subscription = response.stream.timeout(stallTimeout).listen(
      (chunk) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, model.sizeBytes);
      },
      onError: (Object error) {
        if (!done.isCompleted) done.completeError(error);
      },
      onDone: () {
        if (!done.isCompleted) done.complete();
      },
      cancelOnError: true,
    );
    cancelToken?._onCancel = () {
      subscription.cancel();
      if (!done.isCompleted) {
        done.completeError(const DownloadCancelledException());
      }
    };

    try {
      await done.future;
    } on DownloadCancelledException {
      rethrow;
    } on TimeoutException {
      throw const ModelDownloadException(
          'The download stalled. Tap Download to resume where it stopped.');
    } catch (_) {
      throw _interrupted;
    } finally {
      cancelToken?._onCancel = null;
      await sink.flush();
      await sink.close();
    }
  }

  static const _interrupted = ModelDownloadException(
      'The download was interrupted. Check your connection and tap Download to resume.');

  static Future<void> _drain(http.StreamedResponse response) async {
    try {
      await response.stream.drain<void>();
    } catch (_) {
      // Only discarding the body.
    }
  }

  Future<void> _verify(CuratedModel model, File part) async {
    final size = await part.length();
    if (size != model.sizeBytes) {
      throw ModelDownloadException(
          'The download stopped early ($size of ${model.sizeBytes} bytes). Tap Download to resume.');
    }
    final digest = await _hasher(part.path);
    if (digest.toLowerCase() != model.sha256.toLowerCase()) {
      await part.delete();
      throw const ModelDownloadException(
          'The downloaded file was corrupt and has been deleted. Please download it again.');
    }
  }

  Future<StoredModel> _stored(CuratedModel model, String path) async =>
      StoredModel(
        fileName: model.fileName,
        path: path,
        sizeBytes: await File(path).length(),
        curated: model,
      );
}
