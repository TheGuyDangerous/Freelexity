import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/models/model_manager_view_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/llm/model_manager_setup.dart';

import 'package:freelexity/services/llm/on_device/model_loader.dart';
import 'package:freelexity/screens/settings/models/stored_model_commands.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ModelManagerSetup setup;
  late ModelManagerViewModel vm;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = ModelManagerSetup();
    vm = setup.createViewModel();
  });

  tearDown(() {
    vm.dispose();
    setup.deleteFiles();
  });

  test('select saves the model for searches', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'a.gguf');
    await vm.refresh();

    await vm.select(vm.importedModels.single);

    expect(await savedModelFile(), 'a.gguf');
    expect(vm.takeMessage(), contains('will summarize'));
  });

  test('delete removes the file, the selection and the loaded model', () async {
    await setup.store.directory();
    final path = await writeTempGguf(setup.modelsDir, 'a.gguf');
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'a.gguf',
    });
    await vm.refresh();
    await vm.load(vm.importedModels.single);
    expect(setup.host.isLoaded(path), isTrue);

    await vm.delete(vm.importedModels.single);

    expect(await File(path).exists(), isFalse);
    expect(vm.importedModels, isEmpty);
    expect(await savedModelFile(), isNull);
    expect(setup.host.state, ModelLoadState.unloaded);
  });

  test('load and unload drive the shared model host', () async {
    await setup.store.directory();
    final path = await writeTempGguf(setup.modelsDir, 'a.gguf');
    await vm.refresh();
    final model = vm.importedModels.single;

    await vm.load(model);
    expect(vm.isInMemory(model), isTrue);
    expect(vm.hostModelFile, 'a.gguf');
    expect(setup.runtime.loadedPath, path);

    await vm.unload();
    expect(vm.isInMemory(model), isFalse);
    expect(vm.loadState, ModelLoadState.unloaded);
  });

  test('a failed load is reported as a message', () async {
    await setup.store.directory();
    await writeTempGguf(setup.modelsDir, 'a.gguf');
    await vm.refresh();
    setup.runtime.loadError = Exception('not enough memory');

    await vm.load(vm.importedModels.single);

    expect(vm.loadState, ModelLoadState.failed);
    expect(vm.loadError, 'not enough memory');
    expect(vm.takeMessage(), contains('not enough memory'));
  });
}
