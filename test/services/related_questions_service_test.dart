import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/related_questions_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';

class _Provider implements SummarizationProvider {
  _Provider(this.reply);

  final Object reply;
  String? system;
  String? user;
  int? maxTokens;

  @override
  String get id => 'test';

  @override
  String get displayName => 'Test';

  @override
  Future<String> summarize({required String content, required String query}) =>
      throw UnimplementedError();

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) async {
    this.system = system;
    this.user = user;
    this.maxTokens = maxTokens;
    if (reply is Exception) throw reply;
    return reply as String;
  }
}

void main() {
  late _Provider provider;
  late List<LlmSettings> seen;

  RelatedQuestionsService service() => RelatedQuestionsService(
    createProvider: (settings) async {
      seen.add(settings);
      return provider;
    },
  );

  setUp(() {
    provider = _Provider(
      '1. How fast can a jaguar run?\n'
      '2. Where do jaguars live?\n\n'
      '- **What do jaguars eat?**\n'
      '4) Are jaguars endangered?\n'
      '5. One too many?',
    );
    seen = [];
  });

  test('asks the local model, without a Groq key', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });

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
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    useLocale('es');

    await service().generate(query: 'jaguar', summary: 'Felinos.');

    expect(provider.system, endsWith('Write your answer in Spanish.'));
  });

  test('has no questions when the model fails', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    provider = _Provider(const SummarizationException('server offline'));

    expect(await service().generate(query: 'q', summary: 's'), isEmpty);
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
