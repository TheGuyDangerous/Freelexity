import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/llm/replying_provider.dart';

void main() {
  late ReplyingProvider provider;
  late List<LlmSettings> seen;

  RelatedQuestionsService service() => RelatedQuestionsService(
    createProvider: (settings) async {
      seen.add(settings);
      return provider;
    },
  );

  setUp(() {
    provider = ReplyingProvider(
      '1. How fast can a jaguar run?\n'
      '2. Where do jaguars live?\n\n'
      '- **What do jaguars eat?**\n'
      '4) Are jaguars endangered?\n'
      '5. One too many?',
    );
    seen = [];
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
  });

  test('asks the local model, without a Groq key', () async {
    final questions = await service().generate(
      query: 'jaguar',
      summary: 'Big cats.',
    );

    expect(seen.single.provider, SummarizationProviderType.localServer);
    expect(questions, [
      'How fast can a jaguar run?',
      'Where do jaguars live?',
      'What do jaguars eat?',
      'Are jaguars endangered?',
    ]);
    expect(provider.user, contains('Query: jaguar'));
    expect(provider.user, contains('Summary: Big cats.'));
    expect(provider.maxTokens, 350);
  });

  test('keeps an on-device model short', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });

    await service().generate(query: 'jaguar', summary: 'Big cats.');

    expect(provider.maxTokens, 160);
  });

  test('asks Groq only with a Groq key', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await service().generate(query: 'q', summary: 's'), isEmpty);
    expect(seen, isEmpty);

    SharedPreferences.setMockInitialValues({'groqApiKey': 'gsk'});
    expect(await service().generate(query: 'q', summary: 's'), hasLength(4));
    expect(seen.single.provider, SummarizationProviderType.groq);
  });

  test('asks for the questions in the app language', () async {
    useLocale('es');

    await service().generate(query: 'jaguar', summary: 'Felinos.');

    expect(provider.system, endsWith('Write your answer in Spanish.'));
  });

  test('says when the model fails', () async {
    provider = ReplyingProvider(const SummarizationException('server offline'));

    await expectLater(
      service().generate(query: 'q', summary: 's'),
      throwsA(isA<SummarizationException>()),
    );
  });

  test('parseQuestions drops reasoning and empty lines', () {
    expect(
      RelatedQuestionsService.parseQuestions(
        '<think>four?</think>\n\n* First?\n\n• Second?\n',
      ),
      ['First?', 'Second?'],
    );
  });
}
