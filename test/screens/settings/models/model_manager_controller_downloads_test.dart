import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/downloads/download_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ModelManagerSetup setup;
  late ModelManagerController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    controller = setup.createController();
  });

  tearDown(() {
    controller.dispose();
    setup.deleteFiles();
  });

  test('downloads with progress and selects the first model', () async {
    final model = fakeCuratedModel();
    final states = <DownloadState?>[];
    controller.addListener(() => states.add(controller.downloadOf(model)));

    await controller.download(model);

    expect(states.whereType<DownloadState>(), isNotEmpty);
    expect(states.whereType<DownloadState>().last.verifying, isTrue);
    expect(controller.downloadOf(model), isNull);
    expect(controller.storedFor(model), isNotNull);
    expect(await savedModelFile(), model.fileName);
    expect(controller.takeMessage(), '${model.name} is ready.');
    expect(controller.takeMessage(), isNull, reason: 'messages are shown once');
  });

  test('a new download does not replace an existing selection', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'other.gguf',
    });
    await controller.refresh();

    await controller.download(fakeCuratedModel());

    expect(await savedModelFile(), 'other.gguf');
  });

  test('cancel pauses a download and keeps it resumable', () async {
    final model = fakeCuratedModel();
    setup.server.body = StreamController<List<int>>();
    final download = controller.download(model);
    setup.server.body!.add(fakeGgufBytes.sublist(0, 1200));
    while ((controller.downloadOf(model)?.receivedBytes ?? 0) < 1200) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    controller.cancelDownload(model);
    await download;

    expect(controller.takeMessage(), contains('paused'));
    expect(controller.downloadOf(model), isNull);
    expect(controller.storedFor(model), isNull);
    expect(
      controller.partialBytesOf(model),
      0,
      reason: 'only catalog models are tracked for resume',
    );
    expect(await setup.store.partialBytes(model.fileName), 1200);
    await setup.server.body!.close();
  });

  test('a failed download explains itself', () async {
    final model = fakeCuratedModel();
    setup.server.body = StreamController<List<int>>();
    final download = controller.download(model);
    setup.server.body!.add(fakeGgufBytes.sublist(0, 100));
    await setup.server.body!.close();
    await download;

    expect(controller.takeMessage(), contains('stopped early'));
  });
}
