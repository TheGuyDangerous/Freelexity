import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('cancel while listening closes the mic and drops the words', () async {
    await listen();
    input.say('never mind');

    await controller.cancel();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.transcript, isEmpty);
    expect(input.cancelCalls, 1);

    input.say('ghost words');
    input.level(0.9);
    input.end();
    await pumpEventQueue();
    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.transcript, isEmpty);
    expect(controller.level, 0);
    expect(engine.searched, isEmpty);
  });

  test('cancel while searching drops the late result', () async {
    engine.searchGate = Completer();
    await listen();
    input.finalWords = 'slow query';
    final finishing = controller.finishListening();
    await pumpEventQueue();
    expect(controller.processingStep, ProcessingStep.searching);

    await controller.cancel();
    engine.searchGate!.complete(engine.sources);
    await finishing;

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.answer, isNull);
    expect(engine.summarized, isEmpty);
    expect(output.spoken, isEmpty);
  });

  test('cancel while waiting for permission never opens the mic', () async {
    input.prepareGate = Completer();
    final starting = controller.startListening();

    await controller.cancel();
    input.prepareGate!.complete(SpeechReadiness.ready);
    await starting;

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(input.startCalls, 0);
  });

  test('trying again after an error clears it', () async {
    input.readiness = SpeechReadiness.permissionDenied;
    await controller.startListening();
    expect(controller.status, VoiceAssistantStatus.error);

    input.readiness = SpeechReadiness.ready;
    await controller.startListening();

    expect(controller.status, VoiceAssistantStatus.listening);
    expect(controller.error, isNull);
  });
}
