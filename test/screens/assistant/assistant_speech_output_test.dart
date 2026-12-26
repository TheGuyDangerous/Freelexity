import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/assistant/assistant_speech_output.dart';
import 'package:freelexity/services/voice_assistant/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/elevenlabs_speech_output.dart';
import 'package:freelexity/services/voice_assistant/fallback_speech_output.dart';
import 'package:freelexity/services/voice_assistant/tts_speech_output.dart';
import 'package:freelexity/services/voice_assistant/assistant_choices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads with ElevenLabs only when it is fully set up', () {
    expect(speechOutputFor(const AssistantSettings()), isA<TtsSpeechOutput>());
    expect(
      speechOutputFor(
        const AssistantSettings(
          voiceEngine: AssistantVoiceEngine.elevenLabs,
          elevenLabsApiKey: 'sk_test',
        ),
      ),
      isA<TtsSpeechOutput>(),
      reason: 'no voice picked yet',
    );

    final eleven = speechOutputFor(
      const AssistantSettings(
        voiceEngine: AssistantVoiceEngine.elevenLabs,
        elevenLabsApiKey: 'sk_test',
        elevenLabsVoiceId: 'voice-1',
      ),
    );
    expect(eleven, isA<FallbackSpeechOutput>());
    eleven as FallbackSpeechOutput;
    expect(eleven.primary, isA<ElevenLabsSpeechOutput>());
    expect(eleven.fallback, isA<TtsSpeechOutput>());
  });
}
