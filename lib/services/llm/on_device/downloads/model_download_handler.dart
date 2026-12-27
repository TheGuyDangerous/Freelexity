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
    final index = int.parse(update.task.filename);
    if (update.status == TaskStatus.complete) {
      final missing = parts.missing();
      if (missing.isEmpty) return LogicalTaskResponse.complete(context.task);
      if (missing.contains(index)) {
        final error = TaskException('Part $index has a wrong size');
        return LogicalTaskResponse.fail(context.task, error);
      }
    }
    if (update.status == TaskStatus.paused) {
      return LogicalTaskResponse(taskIdsToResume: [update.task.taskId]);
    }
    if (update.status == TaskStatus.canceled) {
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
