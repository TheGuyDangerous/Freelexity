import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('a timeout with nothing heard becomes a no-speech error', () async {
    await listen();

    input.fail(const SpeechInputException(SpeechInputErrorKind.noSpeech));
    await pumpEventQueue();

    expect(controller.error!.kind, VoiceAssistantErrorKind.noSpeech);
    expect(input.cancelCalls, 1);
  });

  test('a timeout after some words answers those words', () async {
    await listen();
    input.say('define serendipity');

    input.fail(const SpeechInputException(SpeechInputErrorKind.noSpeech));
    await pumpEventQueue();

    expect(engine.searched, ['define serendipity']);
    expect(controller.status, VoiceAssistantStatus.responding);
  });

  test('a recogniser failure becomes a speech error', () async {
    await listen();
    input.say('half a sentence');

    input.fail(const SpeechInputException(SpeechInputErrorKind.failed));
    await pumpEventQueue();

    expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
    expect(engine.searched, isEmpty);
  });
}
