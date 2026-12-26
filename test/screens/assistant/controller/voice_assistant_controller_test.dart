import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('shows partial words as they are recognised', () async {
    await listen();
    var notified = 0;
    controller.addListener(() => notified++);

    input.say('what is');
    expect(controller.transcript, 'what is');
    input.say('what is the capital of France');
    expect(controller.transcript, 'what is the capital of France');
    expect(notified, 2);
  });

  test('keeps the level between 0 and 1', () async {
    await listen();

    input.level(0.4);
    expect(controller.level, closeTo(0.4, 1e-9));
    input.level(1.7);
    expect(controller.level, 1.0);
    input.level(-0.3);
    expect(controller.level, 0.0);
    input.level(double.nan);
    expect(controller.level, 0.0);
  });

  test('starts idle with nothing to show', () {
    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.transcript, isEmpty);
    expect(controller.level, 0);
    expect(controller.answer, isNull);
    expect(controller.error, isNull);
    expect(controller.processingStep, isNull);
  });

  test('opens the microphone once permission is there', () async {
    await controller.startListening();

    expect(controller.status, VoiceAssistantStatus.listening);
    expect(input.prepareCalls, 1);
    expect(input.startCalls, 1);
    expect(seen, [VoiceAssistantStatus.idle, VoiceAssistantStatus.listening]);
  });

  test('ignores a second start while already listening', () async {
    await listen();
    await controller.startListening();

    expect(input.prepareCalls, 1);
    expect(input.startCalls, 1);
  });

  test('ignores a second start while the permission prompt is up', () async {
    input.prepareGate = Completer();
    final first = controller.startListening();
    await controller.startListening();
    input.prepareGate!.complete(SpeechReadiness.ready);
    await first;

    expect(input.prepareCalls, 1);
    expect(input.startCalls, 1);
  });
}
