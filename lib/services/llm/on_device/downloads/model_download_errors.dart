import 'dart:io';

import 'package:background_downloader/background_downloader.dart';

import '../../../../l10n/l10n.dart';

class ModelDownloadException implements Exception {
  final String message;

  const ModelDownloadException(this.message);

  @override
  String toString() => message;
}

String downloadErrorMessage(Object? error) {
  final l10n = L10n.current;
  if (error is ModelDownloadException) return error.message;
  if (error is TaskHttpException) {
    return l10n.downloadHttpFailed('${error.httpResponseCode}');
  }
  if (error is TaskFileSystemException) {
    return l10n.downloadSaveFailed(error.description);
  }
  if (error is FileSystemException) {
    return l10n.downloadSaveFailed(error.osError?.message ?? error.message);
  }
  return l10n.downloadInterrupted;
}
