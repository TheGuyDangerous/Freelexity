import 'package:background_downloader/background_downloader.dart';
import 'package:freelexity/services/llm/on_device/catalog/curated_model.dart';
import 'package:freelexity/services/llm/on_device/catalog/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/downloads/download_updates.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_download_task.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_downloads.dart';
import 'package:freelexity/services/llm/on_device/downloads/model_installer.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';

import 'fake_download_phone.dart';
import 'fake_model_downloader.dart';
import 'model_manager_fakes.dart';

class FakeDownloads {
  final ModelStore store;
  final FakeModelDownloader downloader = FakeModelDownloader();
  final FakeNetworkWatch network = FakeNetworkWatch();
  final FakeDownloadDevice device = FakeDownloadDevice();
  final FakeNotificationPermission permission = FakeNotificationPermission();

  FakeDownloads(this.store);

  late final ModelDownloads downloads = ModelDownloads(
    models: [
      ...curatedModels,
      fakeCuratedModel(),
      fakeCuratedModel(id: 'small'),
    ],
    downloader: downloader,
    installer: ModelInstaller(store: store),
    network: network,
    device: device,
    permission: permission,
  );

  Future<void> report(
    CuratedModel model,
    TaskStatus status, [
    TaskException? exception,
  ]) {
    if (status.isFinalState) downloader.records.remove(model.id);
    final task = modelDownloadTask(model, requiresWifi: false);
    return downloads.onStatus(TaskStatusUpdate(task, status, exception));
  }

  void progress(CuratedModel model, double progress) {
    final task = modelDownloadTask(model, requiresWifi: false);
    downloads.onProgress(TaskProgressUpdate(task, progress));
  }

  Future<void> writeParts(CuratedModel model, [List<int>? bytes]) async {
    final part = (await store.partsOf(model)).file(0);
    await part.create(recursive: true);
    await part.writeAsBytes(bytes ?? fakeGgufBytes);
  }

  Future<void> complete(CuratedModel model, [List<int>? bytes]) async {
    await writeParts(model, bytes);
    await report(model, TaskStatus.complete);
  }
}
