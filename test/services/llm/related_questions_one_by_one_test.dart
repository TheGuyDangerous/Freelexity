import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/replying_provider.dart';

void main() {
  test('hands over each question as soon as it is written', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    final service = RelatedQuestionsService(
      createProvider: (_) async => ReplyingProvider(
        '<think>first\nsecond</think>1. How fast?\n2. How heavy?\n3. How old?',
      ),
    );
    final found = <List<String>>[];

    final questions = await service.generate(
      query: 'jaguar',
      summary: 'Big cats.',
      onFound: found.add,
    );

    expect(found.map((questions) => questions.length).toSet(), {0, 1, 2, 3});
    expect(found[1], isEmpty, reason: 'half a question is not shown');
    expect(questions, hasLength(3));
  });
}
