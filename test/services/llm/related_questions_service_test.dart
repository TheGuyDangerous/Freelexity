import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/replying_provider.dart';

void main() {
  late ReplyingProvider provider;

  Future<List<String>> ask({
    String query = 'jaguar',
    List<String> found = const [],
  }) =>
      RelatedQuestionsService(createProvider: (_) async => provider)
          .generate(query: query, summary: 'Big cats.', found: found);

  setUp(() {
    provider = ReplyingProvider(
      '1. How fast can a jaguar run?\n'
      '2. Where do jaguars live?\n\n'
      '- **Question: What do jaguars eat?**\n'
      'Here is one more:\n'
      '4) Are jaguars endangered?\n'
      '5. One too many?',
    );
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
  });

  test('asks the model for four questions, without a Groq key', () async {
    expect(await ask(), [
      'How fast can a jaguar run?',
      'Where do jaguars live?',
      'What do jaguars eat?',
      'Are jaguars endangered?',
    ]);
    expect(provider.user, contains('Someone asked "jaguar"'));
    expect(provider.user, contains('Big cats.'));
    expect(provider.maxTokens, 160);
  });

  test('four questions people ask on Google need no model', () async {
    final found = ['Is it fast?', 'Is it big?', 'Is it rare?', 'Is it loud?'];

    expect(await ask(found: found), found);
    expect(provider.user, isNull);
  });

  test('the model adds only what is missing and new', () async {
    final questions = await ask(
      query: 'What do jaguars eat?',
      found: ['Where do jaguars live', 'what do Jaguars eat', 'Is it fast?'],
    );

    expect(questions, [
      'Where do jaguars live',
      'Is it fast?',
      'How fast can a jaguar run?',
      'Are jaguars endangered?',
    ]);
    expect(provider.system, contains('exactly 2 questions'));
  });

  test('writes them in the language of the question', () async {
    await ask(query: 'जगुआर कहाँ रहता है');
    expect(provider.user, endsWith('without answers, in Hindi.'));
  });

  test('asks Groq only with a Groq key', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await ask(), isEmpty);

    SharedPreferences.setMockInitialValues({'groqApiKey': 'gsk'});
    expect(await ask(), hasLength(4));
  });

  test('keeps the questions it has when the model fails', () async {
    provider = ReplyingProvider(const SummarizationException('offline'));

    expect(await ask(found: ['Is it fast?']), ['Is it fast?']);
    await expectLater(ask(), throwsA(isA<SummarizationException>()));
  });
}
