import '../../../services/voice_assistant/settings/assistant_settings.dart';
import '../../../services/voice_assistant/speaking/eleven_labs_api.dart';
import '../../../services/voice_assistant/speaking/eleven_labs_speech_output.dart';
import '../../../services/voice_assistant/speaking/fallback_speech_output.dart';
import '../../../services/voice_assistant/speaking/speech_output.dart';
import '../../../services/voice_assistant/speaking/tts_speech_output.dart';

SpeechOutput speechOutputFor(AssistantSettings settings) {
  final system = TtsSpeechOutput(
    voiceName: settings.voiceName,
    voiceLocale: settings.voiceLocale,
    speechRate: settings.speechRate,
  );
  if (!settings.usesElevenLabs) return system;
  return FallbackSpeechOutput(
    primary: ElevenLabsSpeechOutput(
      api: ElevenLabsApi(apiKey: settings.elevenLabsApiKey),
      voiceId: settings.elevenLabsVoiceId!,
    ),
    fallback: system,
  );
}
