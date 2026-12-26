import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/model_manager_fakes.dart';
import '../../../helpers/settings/summarization_controller_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SummarizationControllerSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SummarizationControllerSetup();
  });

  tearDown(() => setup.deleteFiles());

  test('loads the saved settings and the selected model file', () async {
    await writeTempGguf(setup.dir, 'mine.gguf');
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });
    final controller = setup.createController();

    await controller.load();

    expect(controller.isLoaded, isTrue);
    expect(controller.settings.provider, SummarizationProviderType.onDevice);
    expect(controller.onDeviceModel?.path, p.join(setup.dir.path, 'mine.gguf'));
  });

  test('a selected file that is gone resolves to no model', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'deleted.gguf',
    });
    final controller = setup.createController();

    await controller.load();

    expect(controller.settings.onDeviceModelFile, 'deleted.gguf');
    expect(controller.onDeviceModel, isNull);
  });

  test('every change is saved straight away', () async {
    final controller = setup.createController();
    await controller.load();

    await controller.setProvider(SummarizationProviderType.localServer);
    await controller.setServerEndpoint(' http://192.168.1.5:11434 ');
    await controller.setServerModel('llama3.2:1b');
    await controller.setServerApiKey('token');

    final saved = await LlmSettingsStore().load();
    expect(saved.provider, SummarizationProviderType.localServer);
    expect(saved.serverEndpoint, 'http://192.168.1.5:11434');
    expect(saved.serverModel, 'llama3.2:1b');
    expect(saved.serverApiKey, 'token');
  });

  test('refreshOnDeviceModel picks up a selection made elsewhere', () async {
    final controller = setup.createController();
    await controller.load();
    expect(controller.onDeviceModel, isNull);

    await writeTempGguf(setup.dir, 'new.gguf');
    final store = LlmSettingsStore();
    await store.save(
      (await store.load()).copyWith(onDeviceModelFile: 'new.gguf'),
    );
    await controller.refreshOnDeviceModel();
    expect(controller.onDeviceModel?.fileName, 'new.gguf');

    await store.save((await store.load()).copyWith(clearOnDeviceModel: true));
    await controller.refreshOnDeviceModel();
    expect(controller.settings.onDeviceModelFile, isNull);
    expect(controller.onDeviceModel, isNull);
  });
}
