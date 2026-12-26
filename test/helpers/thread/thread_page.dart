import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:freelexity/widgets/thread/images/image_section.dart';
import 'package:freelexity/widgets/thread/questions/related_questions.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app/themed_app.dart';
import '../l10n/l10n.dart';
import '../search/fake_search_provider.dart';
import 'live_thread.dart';

Future<void> pumpThread(
  WidgetTester tester,
  Locale locale, {
  List<dynamic>? savedSections,
  SearchService? searchService,
  RelatedQuestionsService? relatedQuestions,
}) async {
  usePhoneSize(tester);
  await tester.pumpWidget(
    themedApp(
      locale: locale,
      ThreadScreen(
        query: 'jaguar',
        searchResults: const [
          {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
        ],
        summary: 'Jaguars are big cats.',
        savedSections: savedSections,
        searchService: searchService,
        relatedQuestionsService: relatedQuestions,
      ),
    ),
  );
  await settleThread(tester);
}

Future<void> pumpThreadWithKeys(
  WidgetTester tester,
  http.Client client, [
  FakeSearchProvider? provider,
]) {
  SharedPreferences.setMockInitialValues({'groqApiKey': 'groq-key'});
  final searchService = SearchService(
    provider: provider ?? FakeSearchProvider(),
    resultCache: TtlCache(ttl: const Duration(minutes: 10)),
    imageCache: TtlCache(ttl: const Duration(minutes: 10)),
  );
  return http.runWithClient(
    () => pumpThread(tester, const Locale('en'), searchService: searchService),
    () => client,
  );
}

List<String>? shownRelatedQuestions(WidgetTester tester) => tester
    .widgetList<RelatedQuestions>(find.byType(RelatedQuestions))
    .firstOrNull
    ?.questions;

List<Map<String, String?>>? shownImages(WidgetTester tester) => tester
    .widgetList<ImageSection>(find.byType(ImageSection))
    .firstOrNull
    ?.images;
