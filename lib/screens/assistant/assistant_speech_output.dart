import '../../services/voice_assistant/assistant_settings.dart';
import '../../services/voice_assistant/elevenlabs_speech_output.dart';
import '../../services/voice_assistant/fallback_speech_output.dart';
import '../../services/voice_assistant/speech_output.dart';
import '../../services/voice_assistant/tts_speech_output.dart';
import '../../services/voice_assistant/elevenlabs_api.dart';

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
