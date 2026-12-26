import 'package:shared_preferences/shared_preferences.dart';

/// How big the voice circle is drawn.
enum AssistantCircleSize {
  small('small', 96),
  medium('medium', 120),
  large('large', 148);

  const AssistantCircleSize(this.storageValue, this.diameter);

  /// The value kept in SharedPreferences.
  final String storageValue;

  /// Diameter in logical pixels.
  final double diameter;

  static AssistantCircleSize fromStorage(String? value) =>
      values.firstWhere((size) => size.storageValue == value,
          orElse: () => AssistantCircleSize.medium);
}

/// How much the voice circle moves.
enum AssistantAnimation {
  /// No pulse or wave; the circle only changes colour with the state.
  off('off', 0),
  calm('calm', 0.5),
  normal('normal', 1),
  lively('lively', 1.5);

  const AssistantAnimation(this.storageValue, this.intensity);

  /// The value kept in SharedPreferences.
  final String storageValue;

  /// Multiplies the pulse, wave and ripple sizes.
  final double intensity;

  static AssistantAnimation fromStorage(String? value) =>
      values.firstWhere((animation) => animation.storageValue == value,
          orElse: () => AssistantAnimation.normal);
}

/// Who reads the assistant's answers out loud.
enum AssistantVoiceEngine {
  /// The phone's text-to-speech engine.
  system('system'),

  /// An ElevenLabs voice, with the phone's voice as the fallback.
  elevenLabs('elevenLabs');

  const AssistantVoiceEngine(this.storageValue);

  /// The value kept in SharedPreferences.
  final String storageValue;

  static AssistantVoiceEngine fromStorage(String? value) =>
      values.firstWhere((engine) => engine.storageValue == value,
          orElse: () => AssistantVoiceEngine.system);
}

/// The user's voice assistant choices, set on the assistant page in
/// Settings and read by the overlay each time it opens.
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

  /// [position] at the bottom of the screen, where the overlay starts.
  static const double bottom = 1;

  /// [position] at the top of the screen.
  static const double top = -1;

  /// The rate the app's text-to-speech uses everywhere else.
  static const double defaultSpeechRate = 0.5;
  static const double minSpeechRate = 0.25;
  static const double maxSpeechRate = 1.0;

  /// Open the microphone as soon as the assistant appears. Off, the overlay
  /// waits for a tap on the circle.
  final bool listenOnOpen;

  /// A short vibration when the microphone opens, an answer arrives or
  /// something fails.
  final bool hapticFeedback;

  final AssistantCircleSize circleSize;
  final AssistantAnimation animation;

  /// The system text-to-speech voice to read answers with, or null for the
  /// default voice of the app's language.
  final String? voiceName;

  /// The locale of [voiceName], which the engine needs to select it.
  final String? voiceLocale;

  /// Text-to-speech speed, from [minSpeechRate] to [maxSpeechRate].
  final double speechRate;

  final AssistantVoiceEngine voiceEngine;
  final String elevenLabsApiKey;

  /// The ElevenLabs voice picked, with its name for the settings page.
  final String? elevenLabsVoiceId;
  final String? elevenLabsVoiceName;

  /// Where the user last dragged the voice circle: from [top] (-1) to
  /// [bottom] (1), as an [Alignment.y].
  final double position;

  /// Whether answers are read by ElevenLabs: it is picked, with a key and a
  /// voice.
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

/// Reads and writes [AssistantSettings] in SharedPreferences.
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
    // The settings page runs in the app's Flutter engine, the overlay in its
    // own, so read what is stored rather than this engine's cached copy.
    await prefs.reload();
    final rate = prefs.getDouble(speechRateKey);
    return AssistantSettings(
      listenOnOpen: prefs.getBool(listenOnOpenKey) ?? true,
      hapticFeedback: prefs.getBool(hapticFeedbackKey) ?? true,
      circleSize:
          AssistantCircleSize.fromStorage(prefs.getString(circleSizeKey)),
      animation: AssistantAnimation.fromStorage(prefs.getString(animationKey)),
      voiceName: prefs.getString(voiceNameKey),
      voiceLocale: prefs.getString(voiceLocaleKey),
      speechRate: rate == null
          ? AssistantSettings.defaultSpeechRate
          : rate.clamp(
              AssistantSettings.minSpeechRate, AssistantSettings.maxSpeechRate),
      voiceEngine:
          AssistantVoiceEngine.fromStorage(prefs.getString(voiceEngineKey)),
      elevenLabsApiKey: prefs.getString(elevenLabsApiKeyKey) ?? '',
      elevenLabsVoiceId: prefs.getString(elevenLabsVoiceIdKey),
      elevenLabsVoiceName: prefs.getString(elevenLabsVoiceNameKey),
      position: (prefs.getDouble(positionKey) ?? AssistantSettings.bottom)
          .clamp(AssistantSettings.top, AssistantSettings.bottom),
    );
  }

  /// Remembers where the voice circle was dragged, keeping the rest.
  Future<void> savePosition(double position) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(positionKey,
        position.clamp(AssistantSettings.top, AssistantSettings.bottom));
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
    await prefs.setDouble(positionKey, settings.position);
    await prefs.setString(voiceEngineKey, settings.voiceEngine.storageValue);
    await prefs.setString(elevenLabsApiKeyKey, settings.elevenLabsApiKey);
    final elevenVoice = settings.elevenLabsVoiceId;
    if (elevenVoice == null) {
      await prefs.remove(elevenLabsVoiceIdKey);
      await prefs.remove(elevenLabsVoiceNameKey);
    } else {
      await prefs.setString(elevenLabsVoiceIdKey, elevenVoice);
      await prefs.setString(
          elevenLabsVoiceNameKey, settings.elevenLabsVoiceName ?? elevenVoice);
    }
  }
}
