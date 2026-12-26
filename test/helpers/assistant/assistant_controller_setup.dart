import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/controller/voice_assistant_controller.dart';

import 'fake_answer_engine.dart';
import '../speech/fake_speech_input.dart';
import '../speech/fake_speech_output.dart';

late FakeSpeechInput input;
late FakeAnswerEngine engine;
late FakeSpeechOutput output;
late VoiceAssistantController controller;
late List<VoiceAssistantStatus> seen;

void setUpAssistantController() {
  setUp(() {
    input = FakeSpeechInput();
    engine = FakeAnswerEngine();
    output = FakeSpeechOutput();
    controller = VoiceAssistantController(
      speechInput: input,
      answerEngine: engine,
      speechOutput: output,
    );
    seen = [];
    controller.addListener(() {
      if (seen.isEmpty || seen.last != controller.status) {
        seen.add(controller.status);
      }
    });
  });
  tearDown(() => output.finish());
}

Future<void> listen() async {
  await controller.startListening();
  expect(controller.status, VoiceAssistantStatus.listening);
}

Future<void> askAndWaitForAnswer(String words) async {
  await listen();
  input.say(words);
  input.finalWords = words;
  unawaited(controller.finishListening());
  await pumpEventQueue();
}
