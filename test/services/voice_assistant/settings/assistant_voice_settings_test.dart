import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_choices.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const store = AssistantSettingsStore();

  test('going back to the default voice forgets the old one', () async {
    SharedPreferences.setMockInitialValues({});
    const withVoice = AssistantSettings(
      voiceName: 'en-gb-x-rjs',
      voiceLocale: 'en-GB',
    );
    await store.save(withVoice);

    await store.save(withVoice.copyWith(clearVoice: true));

    final settings = await store.load();
    expect(settings.voiceName, isNull);
    expect(settings.voiceLocale, isNull);
  });

  test('keeps the ElevenLabs voice and uses it once it is complete', () async {
    SharedPreferences.setMockInitialValues({});
    expect((await store.load()).voiceEngine, AssistantVoiceEngine.system);

    const settings = AssistantSettings(
      voiceEngine: AssistantVoiceEngine.elevenLabs,
      elevenLabsApiKey: 'sk_test',
      elevenLabsVoiceId: 'voice-1',
      elevenLabsVoiceName: 'Rachel',
    );
    await store.save(settings);
    final loaded = await store.load();

    expect(loaded.voiceEngine, AssistantVoiceEngine.elevenLabs);
    expect(loaded.elevenLabsApiKey, 'sk_test');
    expect(loaded.elevenLabsVoiceId, 'voice-1');
    expect(loaded.elevenLabsVoiceName, 'Rachel');
    expect(loaded.usesElevenLabs, isTrue);
    expect(settings.copyWith(elevenLabsApiKey: ' ').usesElevenLabs, isFalse);
    expect(
      const AssistantSettings(
        voiceEngine: AssistantVoiceEngine.elevenLabs,
        elevenLabsApiKey: 'sk_test',
      ).usesElevenLabs,
      isFalse,
      reason: 'no voice picked yet',
    );
  });
}
