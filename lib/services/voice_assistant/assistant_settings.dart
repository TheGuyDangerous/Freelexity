import 'package:shared_preferences/shared_preferences.dart';

enum AssistantCircleSize {
  small('small', 96),
  medium('medium', 120),
  large('large', 148);

  const AssistantCircleSize(this.storageValue, this.diameter);

  final String storageValue;

  final double diameter;

  static AssistantCircleSize fromStorage(String? value) => values.firstWhere(
    (size) => size.storageValue == value,
    orElse: () => AssistantCircleSize.medium,
  );
}

enum AssistantAnimation {
  off('off', 0),
  calm('calm', 0.5),
  normal('normal', 1),
  lively('lively', 1.5);

  const AssistantAnimation(this.storageValue, this.intensity);

  final String storageValue;

  final double intensity;

  static AssistantAnimation fromStorage(String? value) => values.firstWhere(
    (animation) => animation.storageValue == value,
    orElse: () => AssistantAnimation.normal,
  );
}

enum AssistantVoiceEngine {
  system('system'),

  elevenLabs('elevenLabs');

  const AssistantVoiceEngine(this.storageValue);

  final String storageValue;

  static AssistantVoiceEngine fromStorage(String? value) => values.firstWhere(
    (engine) => engine.storageValue == value,
    orElse: () => AssistantVoiceEngine.system,
  );
}

class AssistantSettings {
  const AssistantSettings({
    this.listenOnOpen = true,
    this.hapticFeedback = true,
    this.circleSize = AssistantCircleSize.medium,
    this.animation = AssistantAnimation.normal,
    this.voiceName,
    this.voiceLocale,
    this.speechRate = defaultSpeechRate,
    this.voiceEngine = AssistantVoiceEngine.system,
    this.elevenLabsApiKey = '',
    this.elevenLabsVoiceId,
    this.elevenLabsVoiceName,
    this.position = bottom,
  });

  static const double bottom = 1;

  static const double top = -1;

  static const double defaultSpeechRate = 0.5;
  static const double minSpeechRate = 0.25;
  static const double maxSpeechRate = 1.0;

  final bool listenOnOpen;

  final bool hapticFeedback;

  final AssistantCircleSize circleSize;
  final AssistantAnimation animation;

  final String? voiceName;

  final String? voiceLocale;

  final double speechRate;

  final AssistantVoiceEngine voiceEngine;
  final String elevenLabsApiKey;

  final String? elevenLabsVoiceId;
  final String? elevenLabsVoiceName;

  final double position;

  bool get usesElevenLabs =>
      voiceEngine == AssistantVoiceEngine.elevenLabs &&
      elevenLabsApiKey.trim().isNotEmpty &&
      (elevenLabsVoiceId ?? '').isNotEmpty;

  AssistantSettings copyWith({
    bool? listenOnOpen,
    bool? hapticFeedback,
    AssistantCircleSize? circleSize,
    AssistantAnimation? animation,
    String? voiceName,
    String? voiceLocale,
    bool clearVoice = false,
    double? speechRate,
    AssistantVoiceEngine? voiceEngine,
    String? elevenLabsApiKey,
    String? elevenLabsVoiceId,
    String? elevenLabsVoiceName,
    double? position,
  }) {
    return AssistantSettings(
      listenOnOpen: listenOnOpen ?? this.listenOnOpen,
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      circleSize: circleSize ?? this.circleSize,
      animation: animation ?? this.animation,
      voiceName: clearVoice ? null : (voiceName ?? this.voiceName),
      voiceLocale: clearVoice ? null : (voiceLocale ?? this.voiceLocale),
      speechRate: speechRate ?? this.speechRate,
      voiceEngine: voiceEngine ?? this.voiceEngine,
      elevenLabsApiKey: elevenLabsApiKey ?? this.elevenLabsApiKey,
      elevenLabsVoiceId: elevenLabsVoiceId ?? this.elevenLabsVoiceId,
      elevenLabsVoiceName: elevenLabsVoiceName ?? this.elevenLabsVoiceName,
      position: position ?? this.position,
    );
  }
}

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
