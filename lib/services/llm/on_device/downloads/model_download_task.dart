import 'package:background_downloader/background_downloader.dart';

import '../catalog/curated_model.dart';
import '../storage/model_parts.dart';

const String modelDownloadGroup = 'models';
const String modelPartGroup = 'model-parts';

LogicalTask modelDownloadTask(
  CuratedModel model, {
  required bool requiresWifi,
}) => LogicalTask(
  protocol: modelDownloadGroup,
  group: modelDownloadGroup,
  taskId: model.id,
  displayName: model.name,
  url: '${model.downloadUrl}',
  filename: model.fileName,
  directory: 'models',
  baseDirectory: BaseDirectory.applicationSupport,
  protocolData: {'totalBytes': model.sizeBytes},
  updates: Updates.statusAndProgress,
  requiresWiFi: requiresWifi,
  allowPause: true,
  priority: 0,
);

LogicalSubTaskRequest partRequest(
  LogicalTask task,
  ModelParts parts,
  int index,
) {
  final start = parts.start(index);
  final end = parts.end(index);
  return LogicalSubTaskRequest(
    DownloadTask(
      group: modelPartGroup,
      taskId: '${task.taskId}:$index',
      url: task.url,
      headers: {'Range': 'bytes=$start-${end - 1}'},
      filename: '$index',
      directory: '${task.directory}/${task.filename}$partsSuffix',
      baseDirectory: task.baseDirectory,
      updates: Updates.statusAndProgress,
      requiresWiFi: task.requiresWiFi,
      allowPause: true,
      priority: 0,
      retries: 8,
    ),
    progressWeight: (end - start) / parts.totalBytes,
  );
}
