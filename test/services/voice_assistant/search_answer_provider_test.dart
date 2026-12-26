import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';

void main() {
  setUpAnswerEngine();

  for (final provider in ['localServer', 'onDevice']) {
    test('needs no Groq key with the $provider summarizer', () async {
      SharedPreferences.setMockInitialValues({
        'searchProvider': 'google',
        LlmSettingsStore.providerKey: provider,
      });

      expect(await engine.search('q'), isEmpty);
      expect(search.queries, ['q']);
    });
  }

  test('Google search plus a Groq key is enough', () async {
    SharedPreferences.setMockInitialValues({
      'useGoogleSearch': true,
      'groqApiKey': 'groq',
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
        'groqApiKey': 'groq',
      });
      expect(await engine.search('q'), isEmpty);
      expect(search.queries, ['q']);

      SharedPreferences.setMockInitialValues({
        'searchProvider': 'brave',
        'useGoogleSearch': true,
        'groqApiKey': 'groq',
      });
      await expectLater(
        engine.search('q'),
        throwsA(isA<AnswerEngineNotConfiguredException>()),
      );
    },
  );
}
