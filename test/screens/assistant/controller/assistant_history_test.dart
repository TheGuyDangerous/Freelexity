import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/controller/voice_assistant_controller.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';

import '../../../helpers/assistant/assistant_controller_setup.dart';

import 'package:freelexity/models/voice_answer.dart';

void main() {
  setUpAssistantController();

  group('history', () {
    late List<VoiceAnswer> saved;

    setUp(() {
      saved = [];
      controller.dispose();
      controller = VoiceAssistantController(
        speechInput: input,
        answerEngine: engine,
        speechOutput: output,
        saveAnswer: (answer) async => saved.add(answer),
      );
    });

    test('saves every answer before it is read out', () async {
      await askAndWaitForAnswer('capital of France');

      expect(controller.status, VoiceAssistantStatus.responding);
      expect(saved.single.query, 'capital of France');
      expect(saved.single.summary, '**Paris** is the capital of France.');
      expect(saved.single.sources, hasLength(1));
    });

    test('saves nothing when the search fails', () async {
      engine.searchError = const AnswerEngineException('offline');

      await askAndWaitForAnswer('news today');

      expect(saved, isEmpty);
    });

    test('still answers when the answer cannot be saved', () async {
      controller.dispose();
      controller = VoiceAssistantController(
        speechInput: input,
        answerEngine: engine,
        speechOutput: output,
        saveAnswer: (_) async => throw Exception('disk full'),
      );

      await askAndWaitForAnswer('capital of France');

      expect(controller.status, VoiceAssistantStatus.responding);
      expect(output.spoken, hasLength(1));
    });
  });
}
