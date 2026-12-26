import 'dart:io';

import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:freelexity/services/llm/on_device/storage/model_store.dart';
import 'package:path/path.dart' as p;

import 'fake_downloads.dart';
import 'fake_local_llm_runtime.dart';
import 'model_manager_fakes.dart';

const int gigabyte = 1000 * 1000 * 1000;

Future<String?> savedModelFile() async =>
    (await LlmSettingsStore().load()).onDeviceModelFile;

class ModelManagerSetup {
  final Directory root = Directory.systemTemp.createTempSync('model_manager');
  final FakeLocalLlmRuntime runtime = FakeLocalLlmRuntime();
  final FakeGgufFilePicker picker = FakeGgufFilePicker();

  late final Directory modelsDir = Directory(p.join(root.path, 'models'));
  late final ModelStore store = ModelStore(directory: () async => modelsDir);
  late final FakeDownloads fakes = FakeDownloads(store);
  late final OnDeviceModelHost host = OnDeviceModelHost(
    createRuntime: () => runtime,
  );

  ModelManagerController createController({
    int totalRam = 8 * gigabyte,
    int freeRam = 4 * gigabyte,
  }) {
    return ModelManagerController(
      store: store,
      downloads: fakes.downloads,
      host: host,
      memory: fakeMemory(total: totalRam, available: freeRam),
      picker: picker,
    );
  }

  void deleteFiles() => root.deleteSync(recursive: true);
}
