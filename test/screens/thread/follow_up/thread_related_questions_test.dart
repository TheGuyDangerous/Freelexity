import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/replying_provider.dart';
import '../../../helpers/settings/fake_apis.dart';
import '../../../helpers/thread/thread_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('lists follow-up questions from a local model without Groq', (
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

  testWidgets('lists the follow-up questions Groq suggests', (tester) async {
    await pumpThreadWithKeys(
      tester,
      fakeApis(
        groq: groqReply({
          'role': 'assistant',
          'content':
              '1. How fast can a jaguar run?\n\n2. Where do jaguars live?',
        }),
      ),
    );

    expect(shownRelatedQuestions(tester), [
      'How fast can a jaguar run?',
      'Where do jaguars live?',
    ]);
  });

  testWidgets('lists no follow-up questions when Groq sends no text', (
    tester,
  ) async {
    for (final reply in [
      groqReply({'role': 'assistant'}),
      http.Response(jsonEncode({'choices': <dynamic>[]}), 200),
      http.Response('not json', 200),
    ]) {
      await pumpThreadWithKeys(tester, fakeApis(groq: reply));

      expect(shownRelatedQuestions(tester), isNull, reason: reply.body);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
