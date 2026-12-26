import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/search_answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/llm/chosen_model.dart';
import '../../helpers/llm/fake_claude.dart';

void main() {
  setUpAnswerEngine();

  test('needs a Brave key unless Google search is on', () async {
    SharedPreferences.setMockInitialValues(chosenModel);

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

  test('needs a chosen model', () async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave'});

    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          stringsFor('en').assistantNeedsModel('Freelexity'),
        ),
      ),
    );
  });

  test('needs a Claude key when Claude writes the summary', () async {
    SharedPreferences.setMockInitialValues({
      'searchProvider': 'google',
      LlmSettingsStore.providerKey: 'claude',
    });
    forgetClaudeKey();
    await expectLater(
      engine.search('q'),
      throwsA(isA<AnswerEngineNotConfiguredException>()),
    );

    saveClaudeKey();
    expect(await engine.search('q'), isEmpty);
  });

  test('asks for what is missing in the app language', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues(chosenModel);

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
          stringsFor('fr').assistantNeedsModel('Freelexity'),
        ),
      ),
    );
  });
}
