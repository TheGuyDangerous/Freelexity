import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/search_answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  setUpAnswerEngine();

  test('needs a Brave key unless Google search is on', () async {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'groq'});

    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          SearchAnswerEngine.missingSearchKeyMessage,
        ),
      ),
    );
    expect(search.queries, isEmpty);
  });

  test('needs a Groq key when Groq writes the summary', () async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave'});

    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          SearchAnswerEngine.missingGroqKeyMessage,
        ),
      ),
    );
  });

  test('asks for the missing keys in the app language', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues({'groqApiKey': 'groq'});

    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          "Ajoutez une clé d'API Brave Search ou choisissez Google comme "
              'moteur de recherche dans les paramètres de Freelexity.',
        ),
      ),
    );

    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave'});
    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          startsWith("Ajoutez une clé d'API Groq"),
        ),
      ),
    );
  });
}
