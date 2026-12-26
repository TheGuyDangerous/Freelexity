import 'dart:io';

import 'package:http/http.dart' as http;

import 'download_cancel_token.dart';
import 'model_catalog.dart';
import 'model_checksum.dart';
import 'model_store.dart';
import 'model_transfer.dart';
import 'part_file_writer.dart';

export 'download_cancel_token.dart';
export 'model_download_errors.dart';

class ModelDownloader {
  final ModelStore _store;
  final http.Client? _client;
  final FileHasher _hasher;
  final PartFileOpener _openPart;
  final Duration connectTimeout;
  final Duration stallTimeout;

  ModelDownloader({
    required this._store,
    this._client,
    this._hasher = sha256OfFile,
    PartFileOpener? openPart,
    this.connectTimeout = const Duration(seconds: 30),
    this.stallTimeout = const Duration(seconds: 60),
  }) : _openPart = openPart ?? _openForWriting;

  static Future<RandomAccessFile> _openForWriting(File file, FileMode mode) =>
      file.open(mode: mode);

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

    final part = File('$path$partSuffix');
    var offset = await part.exists() ? await part.length() : 0;
    if (offset > model.sizeBytes) {
      await part.delete();
      offset = 0;
    }

    if (offset < model.sizeBytes) {
      await _transfer(model, part, offset, onProgress, cancelToken);
    } else {
      onProgress?.call(offset, model.sizeBytes);
    }

    await checkModelFile(model, part, _hasher);
    await part.rename(path);
    return _stored(model, path);
  }

  Future<void> _transfer(
    CuratedModel model,
    File part,
    int offset,
    DownloadProgress? onProgress,
    DownloadCancelToken? cancelToken,
  ) async {
    final client = _client ?? http.Client();
    try {
      await ModelTransfer(
        model: model,
        part: part,
        client: client,
        openPart: _openPart,
        connectTimeout: connectTimeout,
        stallTimeout: stallTimeout,
        onProgress: onProgress,
        cancelToken: cancelToken,
      ).run(offset);
    } finally {
      if (_client == null) client.close();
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
