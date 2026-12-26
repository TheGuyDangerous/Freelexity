import 'assistant_choices.dart';

export 'assistant_choices.dart';
export 'assistant_settings_store.dart';

class AssistantSettings {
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
