import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/llm/fake_claude.dart';

void main() {
  setUpAnswerEngine();

  for (final provider in ['localServer', 'onDevice']) {
    test('needs no key at all with the $provider summarizer', () async {
      SharedPreferences.setMockInitialValues({
        LlmSettingsStore.providerKey: provider,
      });

      expect(await engine.search('q'), isEmpty);
      expect(search.queries, ['q']);
    });
  }

  test('a Groq key is enough', () async {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'groq'});

    expect(await engine.search('q'), isEmpty);
    expect(search.queries, ['q']);
  });

  test('needs a Groq key when Groq writes the summary', () async {
    SharedPreferences.setMockInitialValues({});

    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          stringsFor('en').assistantNeedsGroqKey('Freelexity'),
        ),
      ),
    );
  });

  test('needs a Claude key when Claude writes the summary', () async {
    SharedPreferences.setMockInitialValues({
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

  test('asks for a missing Groq key in the app language', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues({});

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
    expect(search.queries, isEmpty);
  });
}
