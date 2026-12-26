import 'package:shared_preferences/shared_preferences.dart';

import 'assistant_settings.dart';
import 'assistant_choices.dart';

class AssistantSettingsStore {
  const AssistantSettingsStore();

  static const String listenOnOpenKey = 'assistantListenOnOpen';
  static const String hapticFeedbackKey = 'assistantHapticFeedback';
  static const String circleSizeKey = 'assistantCircleSize';
  static const String animationKey = 'assistantAnimation';
  static const String voiceNameKey = 'assistantVoiceName';
  static const String voiceLocaleKey = 'assistantVoiceLocale';
  static const String speechRateKey = 'assistantSpeechRate';
  static const String voiceEngineKey = 'assistantVoiceEngine';
  static const String elevenLabsApiKeyKey = 'elevenLabsApiKey';
  static const String elevenLabsVoiceIdKey = 'elevenLabsVoiceId';
  static const String elevenLabsVoiceNameKey = 'elevenLabsVoiceName';
  static const String positionKey = 'assistantPosition';

  Future<AssistantSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final rate = prefs.getDouble(speechRateKey);
    return AssistantSettings(
      listenOnOpen: prefs.getBool(listenOnOpenKey) ?? true,
      hapticFeedback: prefs.getBool(hapticFeedbackKey) ?? true,
      circleSize: AssistantCircleSize.fromStorage(
        prefs.getString(circleSizeKey),
      ),
      animation: AssistantAnimation.fromStorage(prefs.getString(animationKey)),
      voiceName: prefs.getString(voiceNameKey),
      voiceLocale: prefs.getString(voiceLocaleKey),
      speechRate: rate == null
          ? AssistantSettings.defaultSpeechRate
          : rate.clamp(
              AssistantSettings.minSpeechRate,
              AssistantSettings.maxSpeechRate,
            ),
      voiceEngine: AssistantVoiceEngine.fromStorage(
        prefs.getString(voiceEngineKey),
      ),
      elevenLabsApiKey: prefs.getString(elevenLabsApiKeyKey) ?? '',
      elevenLabsVoiceId: prefs.getString(elevenLabsVoiceIdKey),
      elevenLabsVoiceName: prefs.getString(elevenLabsVoiceNameKey),
      position: (prefs.getDouble(positionKey) ?? AssistantSettings.bottom)
          .clamp(AssistantSettings.top, AssistantSettings.bottom),
    );
  }

  Future<void> savePosition(double position) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(
      positionKey,
      position.clamp(AssistantSettings.top, AssistantSettings.bottom),
    );
  }

  Future<void> save(AssistantSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(listenOnOpenKey, settings.listenOnOpen);
    await prefs.setBool(hapticFeedbackKey, settings.hapticFeedback);
    await prefs.setString(circleSizeKey, settings.circleSize.storageValue);
    await prefs.setString(animationKey, settings.animation.storageValue);
    final voice = settings.voiceName;
    final locale = settings.voiceLocale;
    if (voice == null || locale == null) {
      await prefs.remove(voiceNameKey);
      await prefs.remove(voiceLocaleKey);
    } else {
      await prefs.setString(voiceNameKey, voice);
      await prefs.setString(voiceLocaleKey, locale);
    }
    await prefs.setDouble(speechRateKey, settings.speechRate);
    await prefs.setString(voiceEngineKey, settings.voiceEngine.storageValue);
    await prefs.setString(elevenLabsApiKeyKey, settings.elevenLabsApiKey);
    final elevenVoice = settings.elevenLabsVoiceId;
    if (elevenVoice == null) {
      await prefs.remove(elevenLabsVoiceIdKey);
      await prefs.remove(elevenLabsVoiceNameKey);
    } else {
      await prefs.setString(elevenLabsVoiceIdKey, elevenVoice);
      await prefs.setString(
        elevenLabsVoiceNameKey,
        settings.elevenLabsVoiceName ?? elevenVoice,
      );
    }
  }
}
