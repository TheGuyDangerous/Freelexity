import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('idle starts listening', () async {
    await controller.toggle();
    expect(controller.status, VoiceAssistantStatus.listening);
  });

  test('listening finishes the question', () async {
    await listen();
    input.finalWords = 'tap to send';
    output.autoFinish = true;

    await controller.toggle();

    expect(engine.searched, ['tap to send']);
  });

  test('processing cancels', () async {
    engine.searchGate = Completer();
    await listen();
    input.finalWords = 'slow';
    unawaited(controller.finishListening());
    await pumpEventQueue();

    await controller.toggle();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(input.cancelCalls, 1);
  });

  test('responding stops speaking', () async {
    await askAndWaitForAnswer('capital of France');

    await controller.toggle();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.answer, isNotNull);
  });

  test('error tries again', () async {
    input.readiness = SpeechReadiness.unavailable;
    await controller.toggle();
    input.readiness = SpeechReadiness.ready;

    await controller.toggle();

    expect(controller.status, VoiceAssistantStatus.listening);
  });
}
