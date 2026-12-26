import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/settings/summarization_view_model_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SummarizationViewModelSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SummarizationViewModelSetup();
  });

  tearDown(() => setup.deleteFiles());

  test('loads the saved settings and the selected model file', () async {
    await writeTempGguf(setup.dir, 'mine.gguf');
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });
    final vm = setup.createViewModel();

    await vm.load();

    expect(vm.isLoaded, isTrue);
    expect(vm.settings.provider, SummarizationProviderType.onDevice);
    expect(vm.onDeviceModel?.path, p.join(setup.dir.path, 'mine.gguf'));
  });

  test('a selected file that is gone resolves to no model', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'deleted.gguf',
    });
    final vm = setup.createViewModel();

    await vm.load();

    expect(vm.settings.onDeviceModelFile, 'deleted.gguf');
    expect(vm.onDeviceModel, isNull);
  });

  test('every change is saved straight away', () async {
    final vm = setup.createViewModel();
    await vm.load();

    await vm.setProvider(SummarizationProviderType.localServer);
    await vm.setServerEndpoint(' http://192.168.1.5:11434 ');
    await vm.setServerModel('llama3.2:1b');
    await vm.setServerApiKey('token');

    final saved = await LlmSettingsStore().load();
    expect(saved.provider, SummarizationProviderType.localServer);
    expect(saved.serverEndpoint, 'http://192.168.1.5:11434');
    expect(saved.serverModel, 'llama3.2:1b');
    expect(saved.serverApiKey, 'token');
  });

  test('refreshOnDeviceModel picks up a selection made elsewhere', () async {
    final vm = setup.createViewModel();
    await vm.load();
    expect(vm.onDeviceModel, isNull);

    await writeTempGguf(setup.dir, 'new.gguf');
    final store = LlmSettingsStore();
    await store.save(
      (await store.load()).copyWith(onDeviceModelFile: 'new.gguf'),
    );
    await vm.refreshOnDeviceModel();
    expect(vm.onDeviceModel?.fileName, 'new.gguf');

    await store.save((await store.load()).copyWith(clearOnDeviceModel: true));
    await vm.refreshOnDeviceModel();
    expect(vm.settings.onDeviceModelFile, isNull);
    expect(vm.onDeviceModel, isNull);
  });
}
