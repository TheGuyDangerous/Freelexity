import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/controller/voice_assistant_controller.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/fake_answer_engine.dart';
import '../../../helpers/speech/fake_speech_output.dart';
import '../../../helpers/speech/whisper_speech_setup.dart';

void main() {
  setUpWhisperSpeech();

  test('forwards levels and ends after speech then silence', () async {
    await start();

    for (var i = 0; i < 3; i++) {
      recorder.level(-10);
    }
    for (var i = 0; i < 5; i++) {
      recorder.level(-70);
    }
    await pumpEventQueue();

    expect(levels.take(3), everyElement(greaterThan(0.8)));
    expect(levels.skip(3), everyElement(0.0));
    expect(ends, 1, reason: '300 ms of quiet after speech, reported once');
  });

  test('only quiet ends as "no speech" instead of a question', () async {
    await start();

    for (var i = 0; i < 12; i++) {
      recorder.level(-70);
    }
    await pumpEventQueue();

    expect(ends, 0, reason: 'a silent clip must not be sent to Whisper');
    expect(errors.map((e) => e.kind), [SpeechInputErrorKind.noSpeech]);
  });

  test(
    'the assistant says it heard nothing and never transcribes silence',
    () async {
      final controller = VoiceAssistantController(
        speechInput: input,
        answerEngine: FakeAnswerEngine(),
        speechOutput: FakeSpeechOutput(),
      );
      addTearDown(controller.dispose);

      await controller.startListening();
      expect(controller.status, VoiceAssistantStatus.listening);
      for (var i = 0; i < 12; i++) {
        recorder.level(-70);
      }
      await pumpEventQueue();

      expect(controller.status, VoiceAssistantStatus.error);
      expect(controller.error!.kind, VoiceAssistantErrorKind.noSpeech);
      expect(transcribed, isEmpty);
      expect(recorder.cancelCalls, 1, reason: 'the silent clip is dropped');
    },
  );
}
