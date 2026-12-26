import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/llm/chosen_model.dart';
import '../../helpers/llm/fake_claude.dart';

void main() {
  setUpAnswerEngine();

  test('a chosen model is enough', () async {
    SharedPreferences.setMockInitialValues(chosenModel);

    expect(await engine.search('q'), isEmpty);
    expect(search.queries, ['q']);
  });

  test('needs a Claude key when Claude writes the summary', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
    });
    await expectLater(
      engine.search('q'),
      throwsA(isA<AnswerEngineNotConfiguredException>()),
    );

    saveClaudeKey();
    expect(await engine.search('q'), isEmpty);
  });

  test('asks for a model in the app language', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues({});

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
    expect(search.queries, isEmpty);
  });
}
