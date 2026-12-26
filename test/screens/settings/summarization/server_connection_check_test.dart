import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_view_model.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/settings/summarization_view_model_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SummarizationViewModelSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SummarizationViewModelSetup();
  });

  tearDown(() => setup.deleteFiles());

  test(
    'testing the connection lists models and picks one when unset',
    () async {
      final vm = setup.createViewModel();
      await vm.load();
      await vm.setServerEndpoint('http://192.168.1.5:11434');

      await vm.testConnection();

      expect(setup.tested.single.serverEndpoint, 'http://192.168.1.5:11434');
      expect(vm.isTesting, isFalse);
      expect(vm.testResult!.success, isTrue);
      expect(vm.serverModels, ['llama3.2:1b', 'phi3:mini']);
      expect(vm.settings.serverModel, 'llama3.2:1b');
      expect((await LlmSettingsStore().load()).serverModel, 'llama3.2:1b');
    },
  );

  test('a failed test keeps the chosen model and explains why', () async {
    final vm = setup.createViewModel();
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
      modelStore: setup.modelStore,
      createServer: (settings) => LocalServerProvider(
        endpoint: settings.serverEndpoint,
        model: settings.serverModel,
        client: MockClient(
          (_) async => throw const HandshakeException('WRONG_VERSION_NUMBER'),
        ),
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
    final vm = setup.createViewModel();
    await vm.load();
    await vm.setServerEndpoint('http://a:1');
    await vm.testConnection();
    expect(vm.testResult, isNotNull);

    await vm.setServerEndpoint('http://b:2');

    expect(vm.testResult, isNull);
  });
}
