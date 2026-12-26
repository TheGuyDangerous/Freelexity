import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search_provider.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/search_answer_engine.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

class FakeSearchService extends Fake implements SearchService {
  List<Map<String, dynamic>> results = [];
  SearchException? error;
  final List<String> queries = [];

  @override
  Future<List<Map<String, dynamic>>> search(
    String query, {
    int maxResults = SearchService.resultCount,
  }) async {
    queries.add(query);
    if (error case final error?) throw error;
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

class FakeSummarizer extends Fake implements Summarizer {
  String? content;
  String? query;

  @override
  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    this.content = content;
    this.query = query;
    return 'A short summary.';
  }
}

/// Stands in for a local server or on-device model.
class CountingProvider implements SummarizationProvider {
  int calls = 0;

  @override
  String get id => 'server:http://192.168.1.10:11434:llama3.2';

  @override
  String get displayName => 'Local server';

  @override
  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    calls++;
    return 'Local summary of "$query".';
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) => throw UnimplementedError();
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
        throwsA(
          isA<AnswerEngineNotConfiguredException>().having(
            (e) => e.message,
            'message',
            SearchAnswerEngine.missingSearchKeyMessage,
          ),
        ),
      );
      expect(search.queries, isEmpty);
    });

    test('needs a Groq key when Groq writes the summary', () async {
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave'});

      await expectLater(
        engine.search('q'),
        throwsA(
          isA<AnswerEngineNotConfiguredException>().having(
            (e) => e.message,
            'message',
            SearchAnswerEngine.missingGroqKeyMessage,
          ),
        ),
      );
    });

    for (final provider in ['localServer', 'onDevice']) {
      test('needs no Groq key with the $provider summarizer', () async {
        SharedPreferences.setMockInitialValues({
          'searchProvider': 'google',
          LlmSettingsStore.providerKey: provider,
        });

        expect(await engine.search('q'), isEmpty);
        expect(search.queries, ['q']);
      });
    }

    test('Google search plus a Groq key is enough', () async {
      SharedPreferences.setMockInitialValues({
        'useGoogleSearch': true,
        'groqApiKey': 'groq',
      });

      expect(await engine.search('q'), isEmpty);
      expect(search.queries, ['q']);
    });

    test(
      'the provider picked in settings wins over the old Google switch',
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
        await expectLater(
          engine.search('q'),
          throwsA(isA<AnswerEngineNotConfiguredException>()),
        );
      },
    );
  });

  group('search', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        'braveApiKey': 'brave',
        'groqApiKey': 'groq',
      });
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

    final failures = <String, SearchException>{
      'Google blocked the request': const SearchBlockedException(
        SearchProviderType.google,
        SearchBlockReason.unsupportedClient,
      ),
      'Brave rejected the key': const SearchInvalidApiKeyException(
        SearchProviderType.brave,
      ),
      'the provider rate-limited us': const SearchRateLimitException(
        SearchProviderType.google,
      ),
      'the phone is offline': const SearchNetworkException(
        SearchProviderType.brave,
      ),
    };
    failures.forEach((what, error) {
      test('says why when $what', () async {
        search.error = error;

        await expectLater(
          engine.search('q'),
          throwsA(
            isA<AnswerEngineException>().having(
              (e) => e.message,
              'message',
              error.userMessage,
            ),
          ),
        );
        expect(scraper.scraped, isEmpty);
      });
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

  test('passes on why the summary failed', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    engine = SearchAnswerEngine(
      searchService: search,
      scraper: scraper,
      summarizer: Summarizer(
        createProvider: (_) async => throw const SummarizationException(
          'Could not reach the server at http://192.168.1.10:11434.',
        ),
      ),
    );

    await expectLater(
      engine.summarize('q', const [AnswerSource(title: 't', url: 'u')]),
      throwsA(
        isA<AnswerEngineException>().having(
          (e) => e.message,
          'message',
          contains('Could not reach the server'),
        ),
      ),
    );
  });

  test(
    'summarizes with the provider chosen in settings, through the cache',
    () async {
      SharedPreferences.setMockInitialValues({
        'searchProvider': 'google',
        LlmSettingsStore.providerKey: 'localServer',
        LlmSettingsStore.serverEndpointKey: 'http://192.168.1.10:11434',
        LlmSettingsStore.serverModelKey: 'llama3.2',
      });
      final provider = CountingProvider();
      final seen = <LlmSettings>[];
      engine = SearchAnswerEngine(
        searchService: search,
        scraper: scraper,
        summarizer: Summarizer(
          createProvider: (settings) async {
            seen.add(settings);
            return provider;
          },
        ),
      );
      const sources = [AnswerSource(title: 'a', url: 'u1', content: 'page')];

      final first = await engine.summarize('jaguar speed', sources);
      final second = await engine.summarize('jaguar speed', sources);

      expect(first, 'Local summary of "jaguar speed".');
      expect(second, first);
      expect(seen.first.provider, SummarizationProviderType.localServer);
      expect(provider.calls, 1, reason: 'the repeat comes from the cache');
    },
  );

  test('asks for the missing keys in the app language', () async {
    useLocale('fr');
    SharedPreferences.setMockInitialValues({'groqApiKey': 'groq'});

    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          "Ajoutez une clé d'API Brave Search ou choisissez Google comme "
              'moteur de recherche dans les paramètres de Freelexity.',
        ),
      ),
    );

    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave'});
    await expectLater(
      engine.search('q'),
      throwsA(
        isA<AnswerEngineNotConfiguredException>().having(
          (e) => e.message,
          'message',
          startsWith("Ajoutez une clé d'API Groq"),
        ),
      ),
    );
  });
}
