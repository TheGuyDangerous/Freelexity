import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/search_answer_engine.dart';

import '../search/fake_scraper.dart';
import 'answer_engine_fakes.dart';

late FakeResultSearch search;
late FakeScraper scraper;
late FakeSummarizer summarizer;
late SearchAnswerEngine engine;

void setUpAnswerEngine() {
  setUp(() {
    search = FakeResultSearch();
    scraper = FakeScraper();
    summarizer = FakeSummarizer();
    engine = SearchAnswerEngine(
      searchService: search,
      scraper: scraper,
      summarizer: summarizer,
    );
  });
}

Map<String, dynamic> result(int i) => {
  'title': 'Result $i',
  'url': 'https://site$i.example/page',
  'description': 'Snippet $i',
};
