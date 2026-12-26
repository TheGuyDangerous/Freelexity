import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/assistant_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const store = AssistantSettingsStore();

  test(
    'starts listening, with haptics, a medium circle and normal motion',
    () async {
      SharedPreferences.setMockInitialValues({});

      final settings = await store.load();

      expect(settings.listenOnOpen, isTrue);
      expect(settings.hapticFeedback, isTrue);
      expect(settings.circleSize, AssistantCircleSize.medium);
      expect(settings.circleSize.diameter, 120);
      expect(settings.animation, AssistantAnimation.normal);
      expect(settings.voiceName, isNull);
      expect(settings.speechRate, AssistantSettings.defaultSpeechRate);
    },
  );

  test('keeps every choice across restarts', () async {
    SharedPreferences.setMockInitialValues({});
    await store.save(
      const AssistantSettings(
        listenOnOpen: false,
        hapticFeedback: false,
        circleSize: AssistantCircleSize.large,
        animation: AssistantAnimation.off,
        voiceName: 'es-es-x-eed-local',
        voiceLocale: 'es-ES',
        speechRate: 0.75,
      ),
    );

    // A new store, as after a restart of the app or the overlay.
    final settings = await const AssistantSettingsStore().load();

    expect(settings.listenOnOpen, isFalse);
    expect(settings.hapticFeedback, isFalse);
    expect(settings.circleSize, AssistantCircleSize.large);
    expect(settings.animation, AssistantAnimation.off);
    expect(settings.animation.intensity, 0);
    expect(settings.voiceName, 'es-es-x-eed-local');
    expect(settings.voiceLocale, 'es-ES');
    expect(settings.speechRate, 0.75);
  });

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

  test('reads unknown or out-of-range values as the defaults', () async {
    SharedPreferences.setMockInitialValues({
      AssistantSettingsStore.circleSizeKey: 'huge',
      AssistantSettingsStore.animationKey: 'wild',
      AssistantSettingsStore.speechRateKey: 4.0,
    });

    final settings = await store.load();

    expect(settings.circleSize, AssistantCircleSize.medium);
    expect(settings.animation, AssistantAnimation.normal);
    expect(settings.speechRate, AssistantSettings.maxSpeechRate);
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

  test('remembers where the circle was dragged', () async {
    SharedPreferences.setMockInitialValues({});
    expect((await store.load()).position, AssistantSettings.bottom);

    await store.savePosition(-0.4);
    expect((await store.load()).position, -0.4);

    await store.savePosition(-7);
    expect((await store.load()).position, AssistantSettings.top);
  });

  test('saving the other settings leaves the position alone', () async {
    SharedPreferences.setMockInitialValues({});
    await store.savePosition(-0.4);

    await store.save(const AssistantSettings(hapticFeedback: false));

    final loaded = await store.load();
    expect(loaded.hapticFeedback, isFalse);
    expect(loaded.position, -0.4);
  });
}
