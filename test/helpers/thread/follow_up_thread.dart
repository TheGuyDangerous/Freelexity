import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/thread/thread_section_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../app/themed_app.dart';
import 'fake_search_service.dart';
import 'live_thread.dart';

Future<void> pumpFollowUpThread(
  WidgetTester tester,
  FakeSearchService service, {
  List<String> related = const [],
  List<dynamic>? sections,
  Locale locale = const Locale('en'),
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(430, 2000);
  addTearDown(tester.view.reset);
  final answered = {
    'query': 'jaguar',
    'summary': 'Answer to jaguar',
    'relatedQuestions': related,
  };
  await tester.pumpWidget(
    themedApp(
      locale: locale,
      ThreadScreen(
        query: 'jaguar',
        summary: 'Answer to jaguar',
        searchResults: const [],
        searchService: service,
        savedSections: sections ?? [answered],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder sectionOf(String query) => find.byWidgetPredicate(
  (widget) => widget is ThreadSectionWidget && widget.section.query == query,
);

Finder inSection(String query, String text) =>
    find.descendant(of: sectionOf(query), matching: find.text(text));

Future<void> tapAndAnswer(
  WidgetTester tester,
  FakeSearchService service,
  String question,
) async {
  await tester.tap(find.text(question));
  await tester.pump();
  service.answer(question);
  await settleThread(tester);
}
