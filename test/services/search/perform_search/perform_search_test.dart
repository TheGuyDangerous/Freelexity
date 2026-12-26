import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/fake_search_provider.dart';
import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;
  late List<SearchStage> stages;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SearchServiceSetup();
    stages = [];
  });

  Future<Map<String, dynamic>> ask(WidgetTester tester) async {
    final context = await openSearchCaller(tester);
    final result = await tester.runAsync(
      () => setup.build().performSearch(
        context,
        'flutter framework',
        onStage: stages.add,
      ),
    );
    return result!;
  }

  testWidgets('reads the pages with a real address and summarizes', (
    tester,
  ) async {
    final result = await ask(tester);

    expect(result['query'], 'flutter framework');
    expect(result['summary'], 'A short answer.');
    final searchResults = result['searchResults'] as List<Map<String, dynamic>>;
    expect(
      searchResults.first['scrapedContent'],
      'Content of https://one.example/a',
    );
    expect(setup.writer.query, 'flutter framework');
    expect(
      setup.writer.content,
      '[1] One (one.example): Content of https://one.example/a\n'
      '[2] Two (two.example): Content of https://two.example/a',
    );
    expect(stages, [
      SearchStage.searching,
      SearchStage.reading,
      SearchStage.summarizing,
    ]);
  });

  testWidgets('answers from the snippets when the links are hidden', (
    tester,
  ) async {
    setup.provider.results = [
      resultFrom(
        'one.example',
        'One',
        'About one and what it is good for.',
        isLinkHidden: true,
      ),
      resultFrom('two.example', 'Two', '', isLinkHidden: true),
    ];

    await ask(tester);

    expect(setup.scraper.scraped, isEmpty);
    expect(
      setup.writer.content,
      '[1] One (one.example): About one and what it is good for.',
    );
    expect(stages, [SearchStage.searching, SearchStage.summarizing]);
  });
}
