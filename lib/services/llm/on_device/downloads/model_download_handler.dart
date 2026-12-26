import 'package:background_downloader/background_downloader.dart';

import '../storage/model_parts.dart';
import 'model_download_task.dart';

@pragma('vm:entry-point')
LogicalTaskHandler modelDownloadHandler() => ModelDownloadHandler();

class ModelDownloadHandler extends LogicalTaskHandler {
  ModelParts _parts(LogicalTaskContext context) => ModelParts(
    context.filePath(context.task),
    totalBytes: context.task.protocolData['totalBytes'] as int,
  );

  @override
  Future<LogicalTaskResponse> onStart(LogicalTaskContext context) async {
    final parts = _parts(context);
    if (parts.isComplete) return LogicalTaskResponse.complete(context.task);
    return LogicalTaskResponse(
      tasksToEnqueue: [
        for (final index in parts.missing())
          partRequest(context.task, parts, index),
      ],
      progress: parts.receivedBytes / parts.totalBytes,
    );
  }

  @override
  Future<LogicalTaskResponse> onSubTaskStatusUpdate(
    LogicalTaskContext context,
    TaskStatusUpdate update,
  ) async {
    final parts = _parts(context);
    if (update.status == TaskStatus.complete && parts.isComplete) {
      return LogicalTaskResponse.complete(context.task);
    }
    if (update.status == TaskStatus.paused) {
      return LogicalTaskResponse(taskIdsToResume: [update.task.taskId]);
    }
    if (update.status == TaskStatus.canceled) {
      final index = int.parse(update.task.filename);
      return LogicalTaskResponse(
        tasksToEnqueue: [partRequest(context.task, parts, index)],
      );
    }
    if (update.status == TaskStatus.failed ||
        update.status == TaskStatus.notFound) {
      return LogicalTaskResponse.fail(
        context.task,
        update.exception ?? TaskHttpException('Not found', 404),
      );
    }
    return const LogicalTaskResponse();
  }
}
