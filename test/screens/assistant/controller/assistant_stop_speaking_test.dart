import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('stopSpeaking silences the answer but keeps the card', () async {
    await askAndWaitForAnswer('capital of France');
    expect(output.isSpeaking, isTrue);

    await controller.stopSpeaking();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(output.stopCalls, 1);
    expect(controller.answer, isNotNull);
  });

  test('cancel while speaking stops the voice and keeps the answer', () async {
    await askAndWaitForAnswer('capital of France');

    await controller.cancel();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(output.stopCalls, 1);
    expect(controller.answer, isNotNull);
    expect(controller.transcript, 'capital of France');
  });

  test(
    'listening again while speaking stops speech and clears the answer',
    () async {
      await askAndWaitForAnswer('capital of France');

      await controller.startListening();

      expect(output.stopCalls, 1);
      expect(controller.status, VoiceAssistantStatus.listening);
      expect(controller.answer, isNull);
      expect(controller.transcript, isEmpty);
      expect(input.startCalls, 2);
    },
  );
}
