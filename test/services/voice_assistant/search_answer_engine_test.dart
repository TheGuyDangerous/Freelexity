import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/groq_api_service.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/search_answer_engine.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

class FakeSearchService extends Fake implements SearchService {
  List<Map<String, dynamic>> results = [];
  final List<String> queries = [];

  @override
  Future<List<Map<String, dynamic>>> getBasicSearchResults(String query) async {
    queries.add(query);
    return results;
  }
}

class FakeScraper extends Fake implements WebScraperService {
  final Map<String, String> pages = {};
  final List<String> scraped = [];

  /// Pages that never finish loading.
  final Set<String> stalled = {};

  @override
  Future<String> scrapeContent(String url) async {
    scraped.add(url);
    if (stalled.contains(url)) return Completer<String>().future;
    return pages[url] ?? 'Failed to load page: 404';
  }
}

class FakeSummarizer extends Fake implements GroqApiService {
  String? content;
  String? query;

  @override
  Future<String> summarizeContent(String content, String userQuery) async {
    this.content = content;
    query = userQuery;
    return 'A short summary.';
  }
}

Map<String, dynamic> result(int i) => {
      'title': 'Result $i',
      'url': 'https://site$i.example/page',
      'description': 'Snippet $i',
    };

void main() {
  late FakeSearchService search;
  late FakeScraper scraper;
  late FakeSummarizer summarizer;
  late SearchAnswerEngine engine;

  setUp(() {
    search = FakeSearchService();
    scraper = FakeScraper();
    summarizer = FakeSummarizer();
    engine = SearchAnswerEngine(
      searchService: search,
      scraper: scraper,
      summarizer: summarizer,
    );
  });

  group('configuration', () {
    test('needs a Brave key unless Google search is on', () async {
      SharedPreferences.setMockInitialValues({'groqApiKey': 'groq'});

      await expectLater(
        engine.search('q'),
        throwsA(isA<AnswerEngineNotConfiguredException>().having(
            (e) => e.message,
            'message',
            SearchAnswerEngine.missingSearchKeyMessage)),
      );
      expect(search.queries, isEmpty);
    });

    test('needs a Groq key for the summary', () async {
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave'});

      await expectLater(
        engine.search('q'),
        throwsA(isA<AnswerEngineNotConfiguredException>().having(
            (e) => e.message,
            'message',
            SearchAnswerEngine.missingGroqKeyMessage)),
      );
    });

    test('Google search plus a Groq key is enough', () async {
      SharedPreferences.setMockInitialValues(
          {'useGoogleSearch': true, 'groqApiKey': 'groq'});

      expect(await engine.search('q'), isEmpty);
      expect(search.queries, ['q']);
    });

    test('the provider picked in settings wins over the old Google switch',
        () async {
      SharedPreferences.setMockInitialValues({
        'searchProvider': 'google',
        'useGoogleSearch': false,
        'groqApiKey': 'groq',
      });
      expect(await engine.search('q'), isEmpty);
      expect(search.queries, ['q']);

      SharedPreferences.setMockInitialValues({
        'searchProvider': 'brave',
        'useGoogleSearch': true,
        'groqApiKey': 'groq',
      });
      await expectLater(engine.search('q'),
          throwsA(isA<AnswerEngineNotConfiguredException>()));
    });
  });

  group('search', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(
          {'braveApiKey': 'brave', 'groqApiKey': 'groq'});
    });

    test('reads the top five results and trims each page', () async {
      search.results = [for (var i = 1; i <= 7; i++) result(i)];
      scraper.pages['https://site1.example/page'] =
          '  Lots   of\n\n text ${'x' * 600}';

      final sources = await engine.search('speed of light');

      expect(search.queries, ['speed of light']);
      expect(sources, hasLength(5));
      expect(scraper.scraped, hasLength(5));
      expect(sources.first.title, 'Result 1');
      expect(sources.first.snippet, 'Snippet 1');
      expect(sources.first.content, startsWith('Lots of text x'));
      expect(sources.first.content.length, 500);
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

      final sources = await engine.search('q').timeout(
            const Duration(seconds: 5),
            onTimeout: () => fail('search waited for the stalled page'),
          );

      expect(sources.map((s) => s.content), ['Fast page.', '']);
      expect(sources.last.snippet, 'Snippet 2',
          reason: 'the snippet still goes into the summary');
    });

    test('skips results without a url', () async {
      search.results = [
        {'title': 'No link'},
        result(2),
      ];

      final sources = await engine.search('q');

      expect(sources.map((s) => s.title), ['Result 2']);
    });
  });

  test('summarize uses page text, falling back to the snippet', () async {
    final summary = await engine.summarize('jaguar speed', const [
      AnswerSource(title: 'a', url: 'u1', snippet: 's1', content: 'page one'),
      AnswerSource(title: 'b', url: 'u2', snippet: 's2'),
      AnswerSource(title: 'c', url: 'u3'),
    ]);

    expect(summary, 'A short summary.');
    expect(summarizer.query, 'jaguar speed');
    expect(summarizer.content, 'page one s2');
  });

  test('asks for the missing keys in the app language', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues({'groqApiKey': 'groq'});

    await expectLater(
      engine.search('q'),
      throwsA(isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          "Ajoutez une clé d'API Brave Search ou choisissez Google comme "
              'moteur de recherche dans les paramètres de Freelexity.')),
    );

    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave'});
    await expectLater(
      engine.search('q'),
      throwsA(isA<AnswerEngineNotConfiguredException>().having((e) => e.message,
          'message', startsWith("Ajoutez une clé d'API Groq"))),
    );
  });
}
