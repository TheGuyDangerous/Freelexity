import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../l10n/l10n.dart';
import '../catalog/curated_model.dart';
import 'download_cancel_token.dart';
import 'model_download_errors.dart';
import 'part_file_writer.dart';

typedef PartFileOpener = Future<RandomAccessFile> Function(
  File file,
  FileMode mode,
);

class ModelTransfer {
  final CuratedModel model;
  final File part;
  final http.Client client;
  final PartFileOpener openPart;
  final Duration connectTimeout;
  final Duration stallTimeout;
  final DownloadProgress? onProgress;
  final DownloadCancelToken? cancelToken;

  const ModelTransfer({
    required this.model,
    required this.part,
    required this.client,
    required this.openPart,
    required this.connectTimeout,
    required this.stallTimeout,
    this.onProgress,
    this.cancelToken,
  });

  Future<void> run(int offset, {bool mayRestart = true}) async {
    cancelToken?.throwIfCancelled();
    final response = await _request(offset);
    final status = response.statusCode;
    if (status == 416 && mayRestart) {
      await _drain(response);
      if (await part.exists()) await part.delete();
      return run(0, mayRestart: false);
    }
    if (status != 200 && status != 206) {
      await _drain(response);
      throw ModelDownloadException(L10n.current.downloadHttpFailed('$status'));
    }
    if (cancelToken?.isCancelled ?? false) {
      await response.stream.listen(null).cancel();
      throw const DownloadCancelledException();
    }

    final resumes = status == 206;
    final writer = PartFileWriter(
      await _open(response, resumes),
      offset: resumes ? offset : 0,
      totalBytes: model.sizeBytes,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    await writer.write(response.stream.timeout(stallTimeout));
  }

  Future<http.StreamedResponse> _request(int offset) async {
    final request = http.Request('GET', model.downloadUrl);
    if (offset > 0) request.headers['Range'] = 'bytes=$offset-';
    try {
      return await client.send(request).timeout(connectTimeout);
    } on TimeoutException {
      throw ModelDownloadException(L10n.current.downloadNoAnswer);
    } on SocketException {
      throw downloadInterrupted();
    } on http.ClientException {
      throw downloadInterrupted();
    }
  }

  Future<RandomAccessFile> _open(
    http.StreamedResponse response,
    bool resumes,
  ) async {
    final mode = resumes ? FileMode.writeOnlyAppend : FileMode.writeOnly;
    try {
      return await openPart(part, mode);
    } on FileSystemException catch (e) {
      await response.stream.listen(null).cancel();
      throw downloadSaveFailed(e);
    }
  }

  Future<void> _drain(http.StreamedResponse response) async {
    try {
      await response.stream.drain<void>();
    } catch (_) {}
  }
}
