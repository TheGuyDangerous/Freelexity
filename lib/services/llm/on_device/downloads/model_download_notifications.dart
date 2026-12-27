import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/foundation.dart';

import '../../../../l10n/l10n.dart';
import 'model_download_task.dart';

void configureDownloadNotifications(FileDownloader files) {
  const name = '{displayName}';
  final l10n = L10n.current;
  final isAndroid = defaultTargetPlatform == TargetPlatform.android;

  files.configureNotificationForGroup(
    modelDownloadGroup,
    running: isAndroid ? const TaskNotification(name, '{progress}') : null,
    paused: isAndroid ? TaskNotification(name, l10n.downloadPaused) : null,
    complete: TaskNotification(name, l10n.downloadDone),
    error: TaskNotification(name, l10n.downloadFailed),
    progressBar: isAndroid,
  );
}
