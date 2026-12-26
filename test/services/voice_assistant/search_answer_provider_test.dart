import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/llm/chosen_model.dart';

void main() {
  setUpAnswerEngine();

  test('Google search plus a model is enough', () async {
    SharedPreferences.setMockInitialValues({
      'useGoogleSearch': true,
      ...chosenModel,
    });

    expect(await engine.search('q'), isEmpty);
    expect(search.queries, ['q']);
  });

  test(
    'the provider picked in settings wins over the old Google switch',
    () async {
      SharedPreferences.setMockInitialValues({
        'searchProvider': 'google',
        'useGoogleSearch': false,
        ...chosenModel,
      });
      expect(await engine.search('q'), isEmpty);
      expect(search.queries, ['q']);

      SharedPreferences.setMockInitialValues({
        'searchProvider': 'brave',
        'useGoogleSearch': true,
        ...chosenModel,
      });
      await expectLater(
        engine.search('q'),
        throwsA(isA<AnswerEngineNotConfiguredException>()),
      );
    },
  );
}
