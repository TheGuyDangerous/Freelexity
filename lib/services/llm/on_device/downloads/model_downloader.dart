import 'package:background_downloader/background_downloader.dart';

import '../catalog/curated_model.dart';
import 'model_download_handler.dart';
import 'model_download_notifications.dart';
import 'model_download_task.dart';

class ModelDownloader {
  late final FileDownloader _files = FileDownloader();

  Future<void> start({
    required TaskStatusCallback onStatus,
    required TaskProgressCallback onProgress,
  }) async {
    await _files.configure(
      androidConfig: (Config.runInForeground, Config.always),
      iOSConfig: (Config.resourceTimeout, const Duration(days: 7)),
    );
    await _files.registerLogicalTaskHandler(
      protocol: modelDownloadGroup,
      factory: modelDownloadHandler,
    );
    _files.registerCallbacks(
      group: modelDownloadGroup,
      taskStatusCallback: onStatus,
      taskProgressCallback: onProgress,
    );
    configureDownloadNotifications(_files);
    await _files.trackTasksInGroup(
      modelDownloadGroup,
      markDownloadedComplete: false,
    );
    await _files.start(doTrackTasks: false, doRescheduleKilledTasks: false);
  }

  Future<TaskRecord?> activeRecord(CuratedModel model) async {
    if (await _files.taskForId(model.id) == null) return null;
    return _files.database.recordForId(model.id);
  }

  Future<bool> enqueue(CuratedModel model, {required bool requiresWifi}) {
    configureDownloadNotifications(_files);
    return _files.enqueue(_task(model, requiresWifi: requiresWifi));
  }

  Future<void> pause(CuratedModel model) => _files.pause(_task(model));

  Future<bool> resume(CuratedModel model, {required bool requiresWifi}) =>
      _files.resume(_task(model, requiresWifi: requiresWifi));

  Future<void> cancel(CuratedModel model) => _files.cancelTaskWithId(model.id);

  LogicalTask _task(CuratedModel model, {bool requiresWifi = false}) =>
      modelDownloadTask(model, requiresWifi: requiresWifi);
}
