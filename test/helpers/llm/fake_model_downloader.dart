import 'package:background_downloader/background_downloader.dart';
import 'package:freelexity/services/llm/on_device/catalog/curated_model.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_download_task.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_downloader.dart';

class FakeModelDownloader extends ModelDownloader {
  final List<String> calls = [];
  final Map<String, TaskRecord> records = {};
  bool accepts = true;
  void Function()? onEnqueue;

  void remember(
    CuratedModel model,
    TaskStatus status, {
    double progress = 0,
    bool requiresWifi = false,
  }) {
    records[model.id] = TaskRecord(
      modelDownloadTask(model, requiresWifi: requiresWifi),
      status,
      progress,
      model.sizeBytes,
    );
  }

  @override
  Future<void> start({
    required TaskStatusCallback onStatus,
    required TaskProgressCallback onProgress,
  }) async => calls.add('start');

  @override
  Future<TaskRecord?> activeRecord(CuratedModel model) async =>
      records[model.id];

  @override
  Future<bool> enqueue(CuratedModel model, {required bool requiresWifi}) async {
    calls.add('enqueue ${model.id}${requiresWifi ? ' on Wi-Fi' : ''}');
    onEnqueue?.call();
    if (accepts) remember(model, TaskStatus.running);
    return accepts;
  }

  @override
  Future<void> pause(CuratedModel model) async =>
      calls.add('pause ${model.id}');

  @override
  Future<bool> resume(CuratedModel model, {required bool requiresWifi}) async {
    calls.add('resume ${model.id}${requiresWifi ? ' on Wi-Fi' : ''}');
    return records.containsKey(model.id);
  }

  @override
  Future<void> cancel(CuratedModel model) async {
    calls.add('cancel ${model.id}');
    records.remove(model.id);
  }
}
