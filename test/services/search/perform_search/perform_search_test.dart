import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_answer_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/google/google_fixture.dart';
import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  testWidgets('scrapes, summarizes and returns the shared result shape', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    final context = await openSearchCaller(tester);
    final service = setup.build();

    final result = await tester.runAsync(
      () => service.performSearch(context, 'flutter framework'),
    );

    expect(result!['query'], 'flutter framework');
    expect(result['summary'], 'A short answer.');
    final searchResults = result['searchResults'] as List<Map<String, dynamic>>;
    expect(searchResults, hasLength(5));
    expect(
      searchResults.first['scrapedContent'],
      'Content of https://flutter.dev/',
    );
    expect(setup.writer.query, 'flutter framework');
    expect(
      setup.writer.content,
      startsWith('Content of https://flutter.dev/ '),
    );
    expect(setup.errors, isEmpty);
  });

  testWidgets('reports each step as it starts', (tester) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    final context = await openSearchCaller(tester);
    final stages = <SearchStage>[];

    await tester.runAsync(
      () => setup.build().performSearch(
        context,
        'flutter framework',
        onStage: stages.add,
      ),
    );

    expect(stages, [
      SearchStage.searching,
      SearchStage.reading,
      SearchStage.summarizing,
    ]);
  });

  testWidgets('a failed search never navigates by itself', (tester) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.googlePage = fixture('unusual_traffic.html');
    setup.googleStatus = 403;
    final context = await openSearchCaller(tester);
    final service = setup.build();

    final result = await tester.runAsync(
      () => service.performSearch(context, 'flutter'),
    );
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(find.text('caller'), findsOneWidget);
    expect(setup.errors.single, contains('unusual traffic'));
  });
}
