import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantController();

  test('runs listen -> search -> summarise -> speak -> idle', () async {
    await askAndWaitForAnswer('capital of France');

    expect(seen, [
      VoiceAssistantStatus.idle,
      VoiceAssistantStatus.listening,
      VoiceAssistantStatus.processing,
      VoiceAssistantStatus.responding,
    ]);
    expect(engine.searched, ['capital of France']);
    expect(engine.summarized, ['capital of France']);
    expect(controller.answer!.query, 'capital of France');
    expect(controller.answer!.summary, '**Paris** is the capital of France.');
    expect(controller.answer!.sources.single.title, 'Paris - Wikipedia');
    expect(output.spoken, ['Paris is the capital of France.']);
    expect(controller.level, 0);

    output.finish();
    await pumpEventQueue();

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.answer, isNotNull, reason: 'the card stays up');
    expect(controller.transcript, 'capital of France');
  });

  test('answers when the input ends by itself', () async {
    await listen();
    input.say('who wrote Hamlet');
    input.finalWords = 'who wrote Hamlet';

    input.end();
    await pumpEventQueue();

    expect(engine.searched, ['who wrote Hamlet']);
    expect(controller.status, VoiceAssistantStatus.responding);
  });

  test(
    'falls back to the partial words when the final result is empty',
    () async {
      await listen();
      input.say('tallest mountain');
      input.finalWords = '   ';
      output.autoFinish = true;

      await controller.finishListening();

      expect(engine.searched, ['tallest mountain']);
    },
  );

  test('still shows the answer when it cannot be spoken', () async {
    output.speakError = Exception('no TTS engine');

    await askAndWaitForAnswer('capital of France');

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(controller.answer, isNotNull);
    expect(controller.error, isNull);
  });
}
