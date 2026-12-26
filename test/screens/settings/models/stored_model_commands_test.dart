import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_controller.dart';
import 'package:freelexity/screens/settings/models/stored_model_commands.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/on_device/model_loader.dart';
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

  test('select saves the model for searches', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'a.gguf');
    await controller.refresh();

    await controller.select(controller.importedModels.single);

    expect(await savedModelFile(), 'a.gguf');
    expect(controller.takeMessage(), contains('will summarize'));
  });

  test('delete removes the file, the selection and the loaded model', () async {
    await setup.store.directory();
    final path = await writeTempGguf(setup.modelsDir, 'a.gguf');
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'a.gguf',
    });
    await controller.refresh();
    await controller.load(controller.importedModels.single);
    expect(setup.host.isLoaded(path), isTrue);

    await controller.delete(controller.importedModels.single);

    expect(await File(path).exists(), isFalse);
    expect(controller.importedModels, isEmpty);
    expect(await savedModelFile(), isNull);
    expect(setup.host.state, ModelLoadState.unloaded);
  });

  test('load and unload drive the shared model host', () async {
    await setup.store.directory();
    final path = await writeTempGguf(setup.modelsDir, 'a.gguf');
    await controller.refresh();
    final model = controller.importedModels.single;

    await controller.load(model);
    expect(controller.isInMemory(model), isTrue);
    expect(controller.hostModelFile, 'a.gguf');
    expect(setup.runtime.loadedPath, path);

    await controller.unload();
    expect(controller.isInMemory(model), isFalse);
    expect(controller.loadState, ModelLoadState.unloaded);
  });

  test('a failed load is reported as a message', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'a.gguf');
    await controller.refresh();
    setup.runtime.loadError = Exception('not enough memory');

    await controller.load(controller.importedModels.single);

    expect(controller.loadState, ModelLoadState.failed);
    expect(controller.loadError, 'not enough memory');
    expect(controller.takeMessage(), contains('not enough memory'));
  });
}
