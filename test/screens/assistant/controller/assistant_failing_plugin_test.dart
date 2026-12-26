import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('cancel while listening still goes idle', () async {
    await listen();
    input.say('never mind');
    input.cancelError = StateError('recogniser gone');

    await controller.cancel();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.transcript, isEmpty);
    expect(input.cancelCalls, 1);
    input.say('ghost words');
    await pumpEventQueue();
    expect(controller.transcript, isEmpty);
  });

  test('cancel while speaking still goes idle and keeps the answer', () async {
    await askAndWaitForAnswer('capital of France');
    output.stopError = StateError('tts gone');

    await controller.cancel();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.answer, isNotNull);
    expect(output.stopCalls, 1);
  });

  test('stopSpeaking still goes idle', () async {
    await askAndWaitForAnswer('capital of France');
    output.stopError = StateError('tts gone');

    await controller.stopSpeaking();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.answer, isNotNull);
  });

  test('listening again while speaking still opens the mic', () async {
    await askAndWaitForAnswer('capital of France');
    output.stopError = StateError('tts gone');

    await controller.startListening();

    expect(controller.status, VoiceAssistantStatus.listening);
    expect(input.startCalls, 2);

    await controller.cancel();
    await controller.startListening();
    expect(controller.status, VoiceAssistantStatus.listening);
    expect(input.startCalls, 3);
  });

  test(
    'an input that cannot start or be released still ends in an error',
    () async {
      input.startError = StateError('recogniser busy');
      input.cancelError = StateError('recogniser gone');

      await controller.startListening();

      expect(controller.status, VoiceAssistantStatus.error);
      expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
    },
  );

  test('a recogniser error still ends in an error', () async {
    await listen();
    input.cancelError = StateError('recogniser gone');

    input.fail(const SpeechInputException(SpeechInputErrorKind.failed));
    await pumpEventQueue();

    expect(controller.status, VoiceAssistantStatus.error);
    expect(controller.error!.kind, VoiceAssistantErrorKind.speechFailed);
  });

  test('dispose does not throw', () async {
    await listen();
    input.cancelError = StateError('recogniser gone');

    controller.dispose();
    await pumpEventQueue();

    expect(input.cancelCalls, 1);
  });
}
