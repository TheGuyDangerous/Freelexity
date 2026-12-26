import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/replying_provider.dart';
import '../../../helpers/thread/thread_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('lists follow-up questions from the chosen model', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    final local = ReplyingProvider(
      '1. How fast can a jaguar run?\n'
      '2. Where do jaguars live?',
    );

    await pumpThread(
      tester,
      const Locale('en'),
      relatedQuestions: RelatedQuestionsService(
        createProvider: (_) async => local,
      ),
    );

    expect(shownRelatedQuestions(tester), [
      'How fast can a jaguar run?',
      'Where do jaguars live?',
    ]);
    expect(local.user, contains('Summary: Jaguars are big cats.'));
  });

  testWidgets('lists no follow-up questions when the model fails', (
    tester,
  ) async {
    await pumpThread(
      tester,
      const Locale('en'),
      relatedQuestions: RelatedQuestionsService(
        createProvider: (_) async =>
            ReplyingProvider(const SummarizationException('offline')),
      ),
    );

    expect(shownRelatedQuestions(tester), isNull);
  });
}
