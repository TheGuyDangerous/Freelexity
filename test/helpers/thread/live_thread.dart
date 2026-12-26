import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';
import 'package:material_ui/material_ui.dart';

import '../app/themed_app.dart';
import '../l10n/l10n.dart';
import 'fake_search_service.dart';

Future<void> openLiveThread(
  WidgetTester tester,
  FakeSearchService service, {
  RelatedQuestionsService? relatedQuestions,
  Locale locale = const Locale('en'),
}) async {
  usePhoneSize(tester);
  await tester.pumpWidget(
    themedApp(
      locale: locale,
      ThreadScreen(
        query: 'jaguar',
        searchService: service,
        relatedQuestionsService: relatedQuestions,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> settleThread(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> closeThread(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 20));
}

Map<String, dynamic> draft({
  int sources = 0,
  String? summary,
  String? model,
}) => {
  'searchResults': [
    for (var i = 0; i < sources; i++)
      <String, dynamic>{'title': 'Page $i', 'url': 'https://site$i.example'},
  ],
  'summary': summary,
  'model': model,
};
