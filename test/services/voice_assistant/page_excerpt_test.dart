import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/search_answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/llm/chosen_model.dart';

void main() {
  setUpAnswerEngine();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'braveApiKey': 'brave',
    });
  });

  test('drops scraper error text instead of summarising it', () async {
    search.results = [result(1)];

    final sources = await engine.search('q');

    expect(sources.single.content, isEmpty);
  });

  test('does not wait for a page that never loads', () async {
    engine = SearchAnswerEngine(
      searchService: search,
      scraper: scraper,
      summarizer: summarizer,
      pageTimeout: const Duration(milliseconds: 20),
    );
    search.results = [result(1), result(2)];
    scraper.pages['https://site1.example/page'] = 'Fast page.';
    scraper.stalled.add('https://site2.example/page');

    final sources = await engine
        .search('q')
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () => fail('search waited for the stalled page'),
        );

    expect(sources.map((s) => s.content), ['Fast page.', '']);
    expect(
      sources.last.snippet,
      'Snippet 2',
      reason: 'the snippet still goes into the summary',
    );
  });
}
