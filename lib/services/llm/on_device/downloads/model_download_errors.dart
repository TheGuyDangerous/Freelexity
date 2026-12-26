import 'dart:io';

import '../../../../l10n/l10n.dart';

class ModelDownloadException implements Exception {
  final String message;

  const ModelDownloadException(this.message);

  @override
  String toString() => message;
}

class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => 'Download cancelled.';
}

ModelDownloadException downloadInterrupted() =>
    ModelDownloadException(L10n.current.downloadInterrupted);

ModelDownloadException downloadSaveFailed(Object error) {
  final reason = error is FileSystemException
      ? (error.osError?.message ?? error.message)
      : '$error';
  return ModelDownloadException(L10n.current.downloadSaveFailed(reason));
}
