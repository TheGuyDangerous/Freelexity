import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/assistant/controller/assistant_speech_output.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_choices.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/speaking/eleven_labs_speech_output.dart';
import 'package:freelexity/services/voice_assistant/speaking/fallback_speech_output.dart';
import 'package:freelexity/services/voice_assistant/speaking/tts_speech_output.dart';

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
