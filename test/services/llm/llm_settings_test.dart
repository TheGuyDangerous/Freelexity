import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to Groq, the app behaviour before local models', () async {
    SharedPreferences.setMockInitialValues({});

    final settings = await LlmSettingsStore().load();

    expect(settings.provider, SummarizationProviderType.groq);
    expect(settings.requiresGroqKey, isTrue);
    expect(settings.serverEndpoint, isEmpty);
    expect(settings.onDeviceModelFile, isNull);
  });

  test('saves and loads every field', () async {
    SharedPreferences.setMockInitialValues({});
    final store = LlmSettingsStore();

    await store.save(
      const LlmSettings(
        provider: SummarizationProviderType.localServer,
        serverEndpoint: 'http://192.168.1.5:11434',
        serverModel: 'llama3.2:1b',
        serverApiKey: 'token',
        onDeviceModelFile: 'model.gguf',
      ),
    );
    final loaded = await store.load();

    expect(loaded.provider, SummarizationProviderType.localServer);
    expect(loaded.requiresGroqKey, isFalse);
    expect(loaded.serverEndpoint, 'http://192.168.1.5:11434');
    expect(loaded.serverModel, 'llama3.2:1b');
    expect(loaded.serverApiKey, 'token');
    expect(loaded.onDeviceModelFile, 'model.gguf');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(LlmSettingsStore.providerKey), 'localServer');
  });

  test('clearing the on-device model removes it from storage', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.onDeviceModelKey: 'old.gguf',
    });
    final store = LlmSettingsStore();

    final settings = await store.load();
    await store.save(settings.copyWith(clearOnDeviceModel: true));

    expect((await store.load()).onDeviceModelFile, isNull);
  });

  test('an unknown stored provider falls back to Groq', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'somethingNew',
    });

    expect(
      (await LlmSettingsStore().load()).provider,
      SummarizationProviderType.groq,
    );
  });

  test('copyWith keeps fields that are not given', () {
    const original = LlmSettings(
      provider: SummarizationProviderType.onDevice,
      serverModel: 'm',
      onDeviceModelFile: 'a.gguf',
    );

    final changed = original.copyWith(serverEndpoint: 'http://h');

    expect(changed.provider, SummarizationProviderType.onDevice);
    expect(changed.serverModel, 'm');
    expect(changed.serverEndpoint, 'http://h');
    expect(changed.onDeviceModelFile, 'a.gguf');
  });
}
