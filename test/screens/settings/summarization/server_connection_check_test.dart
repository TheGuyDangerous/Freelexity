import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/summarization/summarization_settings_controller.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/settings/summarization_controller_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SummarizationControllerSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SummarizationControllerSetup();
  });

  tearDown(() => setup.deleteFiles());

  test(
    'testing the connection lists models and picks one when unset',
    () async {
      final controller = setup.createController();
      await controller.load();
      await controller.setServerEndpoint('http://192.168.1.5:11434');

      await controller.testConnection();

      expect(setup.tested.single.serverEndpoint, 'http://192.168.1.5:11434');
      expect(controller.isTesting, isFalse);
      expect(controller.testResult!.success, isTrue);
      expect(controller.serverModels, ['llama3.2:1b', 'phi3:mini']);
      expect(controller.settings.serverModel, 'llama3.2:1b');
      expect((await LlmSettingsStore().load()).serverModel, 'llama3.2:1b');
    },
  );

  test('a failed test keeps the chosen model and explains why', () async {
    final controller = setup.createController();
    await controller.load();
    await controller.setServerEndpoint('http://192.168.1.5:11434');
    await controller.setServerModel('mistral');

    await controller.testConnection();

    expect(controller.testResult!.success, isFalse);
    expect(
      controller.testResult!.message,
      contains('no model named "mistral"'),
    );
    expect(controller.settings.serverModel, 'mistral');
  });

  test('a TLS failure ends the test with advice instead of hanging', () async {
    final controller = SummarizationSettingsController(
      modelStore: setup.modelStore,
      createServer: (settings) => LocalServerProvider(
        endpoint: settings.serverEndpoint,
        model: settings.serverModel,
        client: MockClient(
          (_) async => throw const HandshakeException('WRONG_VERSION_NUMBER'),
        ),
      ),
    );
    await controller.load();
    await controller.setServerEndpoint('https://192.168.1.5:11434');

    await controller.testConnection();

    expect(controller.isTesting, isFalse);
    expect(controller.testResult!.success, isFalse);
    expect(controller.testResult!.message, contains('try http://'));
  });

  test('changing the address clears an old test result', () async {
    final controller = setup.createController();
    await controller.load();
    await controller.setServerEndpoint('http://a:1');
    await controller.testConnection();
    expect(controller.testResult, isNotNull);

    await controller.setServerEndpoint('http://b:2');

    expect(controller.testResult, isNull);
  });
}
