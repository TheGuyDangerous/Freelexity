import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/model_manager_view_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/gguf_file_picker.dart';
import 'package:freelexity/services/llm/on_device/model_catalog.dart';
import 'package:freelexity/services/llm/on_device/model_downloader.dart';
import 'package:freelexity/services/llm/on_device/model_downloads.dart';
import 'package:freelexity/services/llm/on_device/model_speed_store.dart';
import 'package:freelexity/services/llm/on_device/model_store.dart';
import 'package:freelexity/services/llm/on_device/on_device_model_host.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_local_llm_runtime.dart';
import '../../helpers/l10n.dart';
import '../../helpers/model_manager_fakes.dart';

const _gb = 1000 * 1000 * 1000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late Directory modelsDir;
  late ModelStore store;
  late FakeModelServer server;
  late FakeLocalLlmRuntime runtime;
  late OnDeviceModelHost host;
  late FakeGgufFilePicker picker;
  late ModelManagerViewModel vm;

  ModelManagerViewModel build({int totalRam = 8 * _gb, int freeRam = 4 * _gb}) {
    return ModelManagerViewModel(
      store: store,
      downloads: ModelDownloads(
        downloader: ModelDownloader(store: store, client: server.client),
      ),
      host: host,
      memory: fakeMemory(total: totalRam, available: freeRam),
      picker: picker,
    );
  }

  Future<String?> selectedFile() async =>
      (await LlmSettingsStore().load()).onDeviceModelFile;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = await Directory.systemTemp.createTemp('model_manager_vm_test');
    modelsDir = Directory(p.join(root.path, 'models'));
    store = ModelStore(directory: () async => modelsDir);
    server = FakeModelServer();
    runtime = FakeLocalLlmRuntime();
    host = OnDeviceModelHost(createRuntime: () => runtime);
    picker = FakeGgufFilePicker();
    vm = build();
  });

  tearDown(() async {
    vm.dispose();
    await root.delete(recursive: true);
  });

  test('knows the last speed of each model and forgets deleted ones', () async {
    await store.directory();
    await writeTempGguf(modelsDir, 'mine.gguf');
    await const ModelSpeedStore().record('mine.gguf', 7.5);

    await vm.refresh();
    final mine = vm.importedModels.single;
    expect(vm.speedOf(mine), 7.5);

    await vm.delete(mine);
    expect(await const ModelSpeedStore().all(), isEmpty);
  });

  test('refresh reports models, storage, RAM and the selection', () async {
    await store.directory();
    await writeTempGguf(modelsDir, 'mine.gguf');
    await File(p.join(modelsDir.path, 'Llama-3.2-1B-Instruct-Q4_K_M.gguf.part'))
        .writeAsBytes(List.filled(300, 0));
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });

    expect(vm.isLoaded, isFalse);
    await vm.refresh();

    expect(vm.isLoaded, isTrue);
    expect(vm.importedModels.single.fileName, 'mine.gguf');
    expect(vm.usedBytes, fakeGgufBytes.length + 300);
    expect(vm.memoryInfo!.totalBytes, closeTo(8 * _gb, 1024));
    expect(vm.selectedFile, 'mine.gguf');
    expect(vm.isSelected(vm.importedModels.single), isTrue);
    final llama = curatedModels.firstWhere(
      (m) => m.fileName == 'Llama-3.2-1B-Instruct-Q4_K_M.gguf',
    );
    expect(vm.storedFor(llama), isNull, reason: 'still downloading');
    expect(vm.partialBytesOf(llama), 300);
  });

  test('downloads with progress and selects the first model', () async {
    final model = fakeCuratedModel();
    final states = <DownloadState?>[];
    vm.addListener(() => states.add(vm.downloadOf(model)));

    await vm.download(model);

    expect(states.whereType<DownloadState>(), isNotEmpty);
    expect(states.whereType<DownloadState>().last.verifying, isTrue);
    expect(vm.downloadOf(model), isNull);
    expect(vm.storedFor(model), isNotNull);
    expect(await selectedFile(), model.fileName);
    expect(vm.takeMessage(), '${model.name} is ready.');
    expect(vm.takeMessage(), isNull, reason: 'messages are shown once');
  });

  test('a new download does not replace an existing selection', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'other.gguf',
    });
    await vm.refresh();

    await vm.download(fakeCuratedModel());

    expect(await selectedFile(), 'other.gguf');
  });

  test('cancel pauses a download and keeps it resumable', () async {
    final model = fakeCuratedModel();
    server.body = StreamController<List<int>>();
    final download = vm.download(model);
    server.body!.add(fakeGgufBytes.sublist(0, 1200));
    // Let the first chunk reach the file.
    while ((vm.downloadOf(model)?.receivedBytes ?? 0) < 1200) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    vm.cancelDownload(model);
    await download;

    expect(vm.takeMessage(), contains('paused'));
    expect(vm.downloadOf(model), isNull);
    expect(vm.storedFor(model), isNull);
    expect(
      vm.partialBytesOf(model),
      0,
      reason: 'only catalog models are tracked for resume',
    );
    expect(await store.partialBytes(model.fileName), 1200);
    await server.body!.close();
  });

  test('a failed download explains itself', () async {
    final model = fakeCuratedModel();
    server.body = StreamController<List<int>>();
    final download = vm.download(model);
    server.body!.add(fakeGgufBytes.sublist(0, 100));
    await server.body!.close();
    await download;

    expect(vm.takeMessage(), contains('stopped early'));
  });

  test('select saves the model for searches', () async {
    await store.directory();
    await writeTempGguf(modelsDir, 'a.gguf');
    await vm.refresh();

    await vm.select(vm.importedModels.single);

    expect(await selectedFile(), 'a.gguf');
    expect(vm.takeMessage(), contains('will summarize'));
  });

  test('delete removes the file, the selection and the loaded model', () async {
    await store.directory();
    final path = await writeTempGguf(modelsDir, 'a.gguf');
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'a.gguf',
    });
    await vm.refresh();
    await vm.load(vm.importedModels.single);
    expect(host.isLoaded(path), isTrue);

    await vm.delete(vm.importedModels.single);

    expect(await File(path).exists(), isFalse);
    expect(vm.importedModels, isEmpty);
    expect(await selectedFile(), isNull);
    expect(host.state, ModelLoadState.unloaded);
  });

  test('imports a picked GGUF and removes the picker copy', () async {
    final picked = await writeTempGguf(root, 'picked.gguf');
    picker.next = PickedFile(path: picked, isTemporaryCopy: true);

    await vm.importModel();

    expect(vm.importedModels.single.fileName, 'picked.gguf');
    expect(await File(picked).exists(), isFalse);
    expect(await selectedFile(), 'picked.gguf');
    expect(vm.isImporting, isFalse);
  });

  test('keeps a picked file that is the user\'s original', () async {
    final picked = await writeTempGguf(root, 'original.gguf');
    picker.next = PickedFile(path: picked, isTemporaryCopy: false);

    await vm.importModel();

    expect(await File(picked).exists(), isTrue);
  });

  test('cancelling the picker changes nothing', () async {
    await vm.importModel();

    expect(picker.calls, 1);
    expect(vm.importedModels, isEmpty);
    expect(vm.isImporting, isFalse);
    expect(vm.takeMessage(), isNull);
  });

  test('rejects a file that is not GGUF', () async {
    final bad = File(p.join(root.path, 'notes.gguf'))
      ..writeAsStringSync('hello');
    picker.next = PickedFile(path: bad.path, isTemporaryCopy: false);

    await vm.importModel();

    expect(vm.importedModels, isEmpty);
    expect(vm.takeMessage(), contains('not a GGUF model file'));
  });

  test('load and unload drive the shared model host', () async {
    await store.directory();
    final path = await writeTempGguf(modelsDir, 'a.gguf');
    await vm.refresh();
    final model = vm.importedModels.single;

    await vm.load(model);
    expect(vm.isInMemory(model), isTrue);
    expect(vm.hostModelFile, 'a.gguf');
    expect(runtime.loadedPath, path);

    await vm.unload();
    expect(vm.isInMemory(model), isFalse);
    expect(vm.loadState, ModelLoadState.unloaded);
  });

  test('a failed load is reported as a message', () async {
    await store.directory();
    await writeTempGguf(modelsDir, 'a.gguf');
    await vm.refresh();
    runtime.loadError = Exception('not enough memory');

    await vm.load(vm.importedModels.single);

    expect(vm.loadState, ModelLoadState.failed);
    expect(vm.loadError, 'not enough memory');
    expect(vm.takeMessage(), contains('not enough memory'));
  });

  test('ramFit compares a model with the device RAM', () async {
    vm.dispose();
    vm = build(totalRam: 4 * _gb, freeRam: 1 * _gb);
    expect(vm.ramFit(2 * _gb), RamFit.unknown, reason: 'before refresh');

    await vm.refresh();

    expect(vm.ramFit(_gb ~/ 2), RamFit.fits);
    expect(vm.ramFit(2 * _gb), RamFit.tight);
    expect(vm.ramFit(3500 * 1000 * 1000), RamFit.tooLarge);
  });

  test('a download goes on after the screen closes', () async {
    final model = fakeCuratedModel();
    server.body = StreamController<List<int>>();
    final download = vm.download(model);
    server.body!.add(fakeGgufBytes.sublist(0, 500));
    while (vm.downloadOf(model)?.receivedBytes != 500) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    // The user leaves the model manager halfway.
    vm.dispose();
    server.body!.add(fakeGgufBytes.sublist(500));
    await server.body!.close();
    await download;

    vm = build();
    await vm.refresh();
    expect(vm.storedFor(model), isNotNull);
    expect(
      await selectedFile(),
      model.fileName,
      reason: 'the first model is selected without the screen too',
    );
  });

  test('a screen opened again shows the download that is running', () async {
    final downloads = ModelDownloads(
      downloader: ModelDownloader(store: store, client: server.client),
    );
    ModelManagerViewModel open() => ModelManagerViewModel(
      store: store,
      downloads: downloads,
      host: host,
      memory: fakeMemory(total: 8 * _gb, available: 4 * _gb),
      picker: picker,
    );
    final model = fakeCuratedModel();
    server.body = StreamController<List<int>>();
    final first = open();
    final download = first.download(model);
    server.body!.add(fakeGgufBytes.sublist(0, 700));
    while (first.downloadOf(model)?.receivedBytes != 700) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    first.dispose();

    final again = open();
    addTearDown(again.dispose);
    expect(again.downloadOf(model)?.receivedBytes, 700);

    again.cancelDownload(model);
    await download;
    expect(again.downloadOf(model), isNull);
    expect(await store.partialBytes(model.fileName), 700);
    await server.body!.close();
  });

  test('writes its messages in the app language', () async {
    useLocale('es');
    final model = fakeCuratedModel();

    await vm.download(model);
    expect(vm.takeMessage(), '${model.name} está listo.');

    final stored = vm.storedFor(model)!;
    await vm.load(stored);
    expect(vm.takeMessage(), '${stored.displayName} está cargado.');
    await vm.unload();
    expect(
      vm.takeMessage(),
      'Modelo liberado; su memoria vuelve a estar disponible.',
    );
  });
}
