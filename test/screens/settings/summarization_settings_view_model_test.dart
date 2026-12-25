import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/summarization_settings_view_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/local_server_provider.dart';
import 'package:freelexity/services/llm/on_device/model_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/model_manager_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late ModelStore modelStore;
  late List<String> serverModels;
  late List<LlmSettings> tested;

  SummarizationSettingsViewModel build() => SummarizationSettingsViewModel(
        modelStore: modelStore,
        createServer: (settings) {
          tested.add(settings);
          return LocalServerProvider(
            endpoint: settings.serverEndpoint,
            model: settings.serverModel,
            client: MockClient((_) async => http.Response(
                  jsonEncode({
                    'data': [
                      for (final m in serverModels) {'id': m}
                    ],
                  }),
                  200,
                )),
          );
        },
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = await Directory.systemTemp.createTemp('summarization_vm_test');
    modelStore = ModelStore(directory: () async => dir);
    serverModels = ['llama3.2:1b', 'phi3:mini'];
    tested = [];
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  test('loads the saved settings and the selected model file', () async {
    await writeTempGguf(dir, 'mine.gguf');
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
      LlmSettingsStore.onDeviceModelKey: 'mine.gguf',
    });
    final vm = build();

    await vm.load();

    expect(vm.isLoaded, isTrue);
    expect(vm.settings.provider, SummarizationProviderType.onDevice);
    expect(vm.onDeviceModel?.path, p.join(dir.path, 'mine.gguf'));
  });

  test('a selected file that is gone resolves to no model', () async {
    SharedPreferences.setMockInitialValues(
        {LlmSettingsStore.onDeviceModelKey: 'deleted.gguf'});
    final vm = build();

    await vm.load();

    expect(vm.settings.onDeviceModelFile, 'deleted.gguf');
    expect(vm.onDeviceModel, isNull);
  });

  test('every change is saved straight away', () async {
    final vm = build();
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

  test('testing the connection lists models and picks one when unset',
      () async {
    final vm = build();
    await vm.load();
    await vm.setServerEndpoint('http://192.168.1.5:11434');

    await vm.testConnection();

    expect(tested.single.serverEndpoint, 'http://192.168.1.5:11434');
    expect(vm.isTesting, isFalse);
    expect(vm.testResult!.success, isTrue);
    expect(vm.serverModels, ['llama3.2:1b', 'phi3:mini']);
    expect(vm.settings.serverModel, 'llama3.2:1b');
    expect((await LlmSettingsStore().load()).serverModel, 'llama3.2:1b');
  });

  test('a failed test keeps the chosen model and explains why', () async {
    final vm = build();
    await vm.load();
    await vm.setServerEndpoint('http://192.168.1.5:11434');
    await vm.setServerModel('mistral');

    await vm.testConnection();

    expect(vm.testResult!.success, isFalse);
    expect(vm.testResult!.message, contains('no model named "mistral"'));
    expect(vm.settings.serverModel, 'mistral');
  });

  test('a TLS failure ends the test with advice instead of hanging', () async {
    final vm = SummarizationSettingsViewModel(
      modelStore: modelStore,
      createServer: (settings) => LocalServerProvider(
        endpoint: settings.serverEndpoint,
        model: settings.serverModel,
        client: MockClient((_) async =>
            throw const HandshakeException('WRONG_VERSION_NUMBER')),
      ),
    );
    await vm.load();
    await vm.setServerEndpoint('https://192.168.1.5:11434');

    await vm.testConnection();

    expect(vm.isTesting, isFalse);
    expect(vm.testResult!.success, isFalse);
    expect(vm.testResult!.message, contains('try http://'));
  });

  test('changing the address clears an old test result', () async {
    final vm = build();
    await vm.load();
    await vm.setServerEndpoint('http://a:1');
    await vm.testConnection();
    expect(vm.testResult, isNotNull);

    await vm.setServerEndpoint('http://b:2');

    expect(vm.testResult, isNull);
  });

  test('refreshOnDeviceModel picks up a selection made elsewhere', () async {
    final vm = build();
    await vm.load();
    expect(vm.onDeviceModel, isNull);

    await writeTempGguf(dir, 'new.gguf');
    final store = LlmSettingsStore();
    await store
        .save((await store.load()).copyWith(onDeviceModelFile: 'new.gguf'));
    await vm.refreshOnDeviceModel();
    expect(vm.onDeviceModel?.fileName, 'new.gguf');

    await store.save((await store.load()).copyWith(clearOnDeviceModel: true));
    await vm.refreshOnDeviceModel();
    expect(vm.settings.onDeviceModelFile, isNull);
    expect(vm.onDeviceModel, isNull);
  });
}
