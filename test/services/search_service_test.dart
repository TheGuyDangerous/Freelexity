import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/google_search_service.dart';
import 'package:freelexity/services/groq_api_service.dart';
import 'package:freelexity/services/llm/groq_provider.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search_provider.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/l10n.dart';

String fixture(String name) =>
    File('test/fixtures/google/$name').readAsStringSync();

class FakeScraper implements WebScraperService {
  FakeScraper({this.onScrape});

  final void Function(String url)? onScrape;

  @override
  Future<String> scrapeContent(String url) async {
    onScrape?.call(url);
    return 'Content   of\n$url';
  }
}

class FakeGroq extends Fake implements GroqApiService {
  String? content;
  String? query;
  Exception? failure;

  @override
  Future<String> summarizeContent(String content, String userQuery) async {
    this.content = content;
    query = userQuery;
    if (failure != null) throw failure!;
    return 'A short answer.';
  }
}

class NoJitter implements Random {
  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => false;
}

const braveWebBody = {
  'web': {
    'results': [
      {
        'title': 'Flutter',
        'url': 'https://flutter.dev/',
        'description': 'Build <strong>apps</strong>.',
        'age': '2 days ago',
      },
      {'title': 'Dart', 'url': 'https://dart.dev/', 'description': 'Dart.'},
    ],
  },
};

const braveImagesBody = {
  'results': [
    {
      'source': 'flutter.dev',
      'thumbnail': {'src': 'https://imgs.search.brave.com/flutter.png'},
    },
  ],
};

const _toastChannel = MethodChannel('PonnamKarthik/fluttertoast');

/// Answers Brave search, the result pages and a local LLM server, and
/// records every request, so a search runs end to end without a network.
class _FakeInternet {
  _FakeInternet({
    this.chatStatus = 200,
    this.braveStatus = 200,
    this.pageStatus = 200,
  });

  final int chatStatus;
  final int braveStatus;
  final int pageStatus;
  final List<http.Request> requests = [];

  Iterable<http.Request> get chatRequests =>
      requests.where((r) => r.url.path == '/v1/chat/completions');

  late final MockClient client = MockClient((request) async {
    requests.add(request);
    final url = request.url;
    if (url.host == 'api.search.brave.com') {
      if (braveStatus != 200) return http.Response('', braveStatus);
      return http.Response(
        jsonEncode({
          'web': {
            'results': [
              {
                'title': 'One',
                'url': 'https://one.example/a',
                'description': 'About <strong>one</strong>.',
              },
              {'title': 'Two', 'url': 'https://two.example/b'},
            ],
          },
        }),
        200,
      );
    }
    if (url.host == '192.168.1.5') {
      if (chatStatus != 200) {
        return http.Response(
          jsonEncode({'error': 'model "llama3.2:1b" not found'}),
          chatStatus,
        );
      }
      return http.Response(
        jsonEncode({
          'choices': [
            {
              'message': {'content': 'Summary from the local model.'},
            },
          ],
        }),
        200,
      );
    }
    return http.Response(
      '<html><body><main><p>Text of ${url.host}</p></main></body></html>',
      pageStatus,
    );
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Uri> braveRequests;
  late List<Uri> googleRequests;
  late String googlePage;
  late int googleStatus;
  late List<String> errors;
  late FakeGroq groq;

  setUp(() {
    braveRequests = [];
    googleRequests = [];
    googlePage = fixture('web_results.html');
    googleStatus = 200;
    errors = [];
    groq = FakeGroq();
  });

  SearchService buildService() {
    var now = DateTime.utc(2026, 1, 1);
    final google = GoogleSearchService(
      client: MockClient((request) async {
        googleRequests.add(request.url);
        return http.Response(
          googlePage,
          googleStatus,
          headers: {'content-type': 'text/html; charset=utf-8'},
        );
      }),
      clock: () => now,
      sleep: (duration) async => now = now.add(duration),
      random: NoJitter(),
    );
    return SearchService(
      httpClient: MockClient((request) async {
        braveRequests.add(request.url);
        expect(request.headers['X-Subscription-Token'], 'brave-key');
        final body = request.url.path.endsWith('/images/search')
            ? braveImagesBody
            : braveWebBody;
        return http.Response(
          jsonEncode(body),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
      googleSearchService: google,
      webScraperService: FakeScraper(),
      summarizer: Summarizer(
        createProvider: (_) async => GroqProvider(api: groq),
      ),
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
      imageCache: TtlCache(ttl: const Duration(minutes: 10)),
      showError: errors.add,
    );
  }

  Future<BuildContext> openLoadingScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const Text('loading')),
            ),
            child: const Text('home'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.pumpAndSettle();
    return tester.element(find.text('loading'));
  }

  group('provider selection', () {
    test('uses Brave by default with the saved key', () async {
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});

      final results = await buildService().search('flutter');

      expect(braveRequests, hasLength(1));
      expect(googleRequests, isEmpty);
      expect(results.map((r) => r['url']), [
        'https://flutter.dev/',
        'https://dart.dev/',
      ]);
      expect(results.first['description'], 'Build apps.');
      expect(results.first['provider'], 'brave');
    });

    test(
      'existing useGoogleSearch users get Google and are migrated',
      () async {
        SharedPreferences.setMockInitialValues({'useGoogleSearch': true});

        final results = await buildService().search('flutter framework');

        expect(googleRequests, hasLength(1));
        expect(braveRequests, isEmpty);
        expect(results, hasLength(SearchService.resultCount));
        expect(results.first['provider'], 'google');
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('searchProvider'), 'google');
      },
    );

    test('both providers return the same result shape', () async {
      SharedPreferences.setMockInitialValues({
        'searchProvider': 'brave',
        'braveApiKey': 'brave-key',
      });
      final service = buildService();
      final brave = await service.search('flutter');

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('searchProvider', 'google');
      final google = await service.search('flutter');

      expect(brave.first.keys.toSet(), google.first.keys.toSet());
      expect(google.first.keys.toSet(), {
        'title',
        'url',
        'description',
        'date',
        'favicon',
        'provider',
      });
    });
  });

  group('cache', () {
    test('repeated queries skip the network', () async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      final service = buildService();

      await service.search('Flutter framework');
      await service.search('  flutter   FRAMEWORK ');

      expect(googleRequests, hasLength(1));
    });

    test('cached results come back as fresh maps', () async {
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});
      final service = buildService();

      final first = await service.search('flutter');
      first.first['scrapedContent'] = 'added by the caller';
      final second = await service.search('flutter');

      expect(braveRequests, hasLength(1));
      expect(second.first.containsKey('scrapedContent'), isFalse);
    });

    test('the cache is per provider and skips empty results', () async {
      SharedPreferences.setMockInitialValues({
        'searchProvider': 'google',
        'braveApiKey': 'brave-key',
      });
      googlePage = fixture('no_results.html');
      final service = buildService();

      expect(await service.search('flutter'), isEmpty);
      expect(await service.search('flutter'), isEmpty);
      expect(googleRequests, hasLength(2));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('searchProvider', 'brave');
      expect(await service.search('flutter'), hasLength(2));
      expect(braveRequests, hasLength(1));
    });
  });

  group('errors', () {
    test('search throws typed errors', () async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'brave'});
      await expectLater(
        buildService().search('flutter'),
        throwsA(isA<SearchMissingApiKeyException>()),
      );

      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('captcha.html');
      googleStatus = 429;
      await expectLater(
        buildService().search('flutter'),
        throwsA(
          isA<SearchBlockedException>().having(
            (e) => e.reason,
            'reason',
            SearchBlockReason.captcha,
          ),
        ),
      );
    });

    test('getBasicSearchResults turns failures into an empty list', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await buildService().getBasicSearchResults('flutter'), isEmpty);
      expect(braveRequests, isEmpty, reason: 'no key, no request');

      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('consent.html');
      expect(await buildService().getBasicSearchResults('flutter'), isEmpty);
      expect(await buildService().getBasicSearchResults('   '), isEmpty);
    });

    test('an unexpected error gives an empty list too', () async {
      // The loading screen waits for these results: an error that escapes
      // would leave it loading forever.
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});
      final service = SearchService(
        httpClient: MockClient((_) => throw StateError('broken')),
        resultCache: TtlCache(ttl: const Duration(minutes: 10)),
        imageCache: TtlCache(ttl: const Duration(minutes: 10)),
      );

      expect(await service.getBasicSearchResults('flutter'), isEmpty);
      expect(await service.searchImages('flutter'), isEmpty);
    });

    testWidgets('a failure is not reported after the user left', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});
      final reply = Completer<http.Response>();
      final service = SearchService(
        httpClient: MockClient((_) => reply.future),
        resultCache: TtlCache(ttl: const Duration(minutes: 10)),
        showError: errors.add,
      );
      final context = await openLoadingScreen(tester);

      final search = service.performSearch(context, 'flutter');
      await tester.pumpWidget(const SizedBox());
      reply.complete(http.Response('', 500));

      expect(await search, isNull);
      expect(errors, isEmpty);
    });

    for (final provider in SearchProviderType.values) {
      testWidgets(
        'a ${provider.name} search the user left is not read or summarized',
        (tester) async {
          SharedPreferences.setMockInitialValues({
            'searchProvider': provider.name,
            'braveApiKey': 'brave-key',
          });
          final context = await openLoadingScreen(tester);
          final pages = <String>[];
          final resultCache = TtlCache<String, List<SearchResult>>(
            ttl: const Duration(minutes: 10),
          );

          // All in real time, as Google pages are parsed in an isolate.
          final result = await tester.runAsync(() async {
            final asked = Completer<void>();
            final reply = Completer<http.Response>();
            final client = MockClient((_) {
              asked.complete();
              return reply.future;
            });
            final search = SearchService(
              httpClient: client,
              googleSearchService: GoogleSearchService(client: client),
              webScraperService: FakeScraper(onScrape: pages.add),
              summarizer: Summarizer(
                createProvider: (_) async => GroqProvider(api: groq),
              ),
              resultCache: resultCache,
              showError: errors.add,
            ).performSearch(context, 'flutter');

            await asked.future;
            await tester.pumpWidget(const SizedBox());
            expect(context.mounted, isFalse);
            reply.complete(
              http.Response(
                provider == SearchProviderType.google
                    ? googlePage
                    : jsonEncode(braveWebBody),
                200,
                headers: {'content-type': 'text/html; charset=utf-8'},
              ),
            );
            return search;
          });

          expect(resultCache.length, 1, reason: 'the search itself succeeded');
          expect(result, isNull);
          expect(pages, isEmpty);
          expect(groq.query, isNull);
          expect(errors, isEmpty);
        },
      );
    }

    test('validateBraveApiKey uses the injected client', () async {
      expect(await buildService().validateBraveApiKey('brave-key'), isTrue);
      expect(braveRequests.single.queryParameters['q'], 'test');
    });
  });

  group('searchImages', () {
    test('Brave images keep the url, websiteName and favicon keys', () async {
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});

      final images = await buildService().searchImages('flutter logo');

      expect(braveRequests.single.path, '/res/v1/images/search');
      expect(images, [
        {
          'url': 'https://imgs.search.brave.com/flutter.png',
          'websiteName': 'flutter.dev',
          'favicon': null,
        },
      ]);
    });

    test('Google users get images scraped from Google Images', () async {
      SharedPreferences.setMockInitialValues({'useGoogleSearch': true});
      googlePage = fixture('image_results.html');

      final images = await buildService().searchImages('flutter logo');

      expect(googleRequests.single.queryParameters['udm'], '2');
      expect(braveRequests, isEmpty);
      expect(images.map((i) => i['websiteName']), [
        'docs.flutter.dev',
        'wikipedia.org',
        'pub.dev',
      ]);
      expect(images.first.keys.toSet(), {'url', 'websiteName', 'favicon'});
    });

    test('repeated image searches are cached', () async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('image_results.html');
      final service = buildService();

      await service.searchImages('flutter logo');
      await service.searchImages('Flutter Logo');

      expect(googleRequests, hasLength(1));
    });

    test('failures and a missing key give an empty list', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await buildService().searchImages('flutter'), isEmpty);
      expect(braveRequests, isEmpty);

      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('enable_javascript.html');
      expect(await buildService().searchImages('flutter'), isEmpty);
      expect(await buildService().searchImages(' '), isEmpty);
    });
  });

  /// Searches the way ThreadLoadingScreen does: it closes itself when
  /// performSearch returns null.
  Future<Map<String, dynamic>?> searchFromLoadingScreen(
    WidgetTester tester,
    SearchService service,
    BuildContext context, {
    String query = 'flutter',
    http.Client? client,
  }) async {
    final result = await tester.runAsync(() async {
      Future<Map<String, dynamic>?> perform() =>
          service.performSearch(context, query);
      final result = await (client == null
          ? perform()
          : http.runWithClient(perform, () => client));
      if (context.mounted && result == null) {
        expect(
          ModalRoute.of(context)!.isCurrent,
          isTrue,
          reason: 'performSearch leaves the screens to its caller',
        );
        Navigator.of(context).pop();
      }
      return result;
    });
    await tester.pumpAndSettle();
    return result;
  }

  void expectBackHome() {
    expect(find.text('loading'), findsNothing);
    expect(
      find.text('home'),
      findsOneWidget,
      reason: 'only the loading screen closes, not the screen below it',
    );
  }

  group('performSearch', () {
    testWidgets('scrapes, summarizes and returns the shared result shape', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      final context = await openLoadingScreen(tester);
      final service = buildService();

      final result = await tester.runAsync(
        () => service.performSearch(context, 'flutter framework'),
      );

      expect(result!['query'], 'flutter framework');
      expect(result['summary'], 'A short answer.');
      final searchResults =
          result['searchResults'] as List<Map<String, dynamic>>;
      expect(searchResults, hasLength(5));
      expect(
        searchResults.first['scrapedContent'],
        'Content of https://flutter.dev/',
      );
      expect(groq.query, 'flutter framework');
      expect(groq.content, startsWith('Content of https://flutter.dev/ '));
      expect(errors, isEmpty);
    });

    testWidgets('reports each step as it starts', (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      final context = await openLoadingScreen(tester);
      final stages = <SearchStage>[];

      await tester.runAsync(
        () => buildService().performSearch(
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

    testWidgets('a Google CAPTCHA closes only the loading screen, with a '
        'clear message', (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('captcha.html');
      googleStatus = 429;
      final context = await openLoadingScreen(tester);

      final result = await searchFromLoadingScreen(
        tester,
        buildService(),
        context,
      );

      expect(result, isNull);
      expectBackHome();
      expect(errors, [
        const SearchBlockedException(
          SearchProviderType.google,
          SearchBlockReason.captcha,
        ).userMessage,
      ]);
    });

    testWidgets(
      'the enable-JavaScript page Google serves today does the same',
      (tester) async {
        SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
        googlePage = fixture('enable_javascript.html');
        final context = await openLoadingScreen(tester);

        final result = await searchFromLoadingScreen(
          tester,
          buildService(),
          context,
        );

        expect(result, isNull);
        expectBackHome();
        expect(errors.single, contains('full web browsers'));
      },
    );

    testWidgets('a missing Brave key closes only the loading screen', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final context = await openLoadingScreen(tester);

      final result = await searchFromLoadingScreen(
        tester,
        buildService(),
        context,
      );

      expect(result, isNull);
      expectBackHome();
      expect(errors.single, contains('Brave Search API key'));
    });

    testWidgets('a failing summary closes only the loading screen', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      groq.failure = Exception('Groq is down');
      final context = await openLoadingScreen(tester);

      final result = await searchFromLoadingScreen(
        tester,
        buildService(),
        context,
      );

      expect(result, isNull);
      expectBackHome();
      expect(errors.single, contains('check your internet connection'));
    });

    testWidgets('a summarizer error is shown in its own words', (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      groq.failure = const SummarizationException('Groq needs a key.');
      final context = await openLoadingScreen(tester);

      final result = await searchFromLoadingScreen(
        tester,
        buildService(),
        context,
      );

      expect(result, isNull);
      expectBackHome();
      expect(errors, ['Groq needs a key.']);
    });

    testWidgets('a failed search never navigates by itself', (tester) async {
      // ThreadScreen runs follow-up searches with its own context; a failure
      // must not close the thread.
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('unusual_traffic.html');
      googleStatus = 403;
      final context = await openLoadingScreen(tester);
      final service = buildService();

      final result = await tester.runAsync(
        () => service.performSearch(context, 'flutter'),
      );
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.text('loading'), findsOneWidget);
      expect(errors.single, contains('unusual traffic'));
    });
  });

  group('performSearch with the providers from settings', () {
    late List<String> toasts;

    setUp(() {
      SharedPreferences.setMockInitialValues({
        'braveApiKey': 'brave-key',
        LlmSettingsStore.providerKey: 'localServer',
        LlmSettingsStore.serverEndpointKey: 'http://192.168.1.5:11434',
        LlmSettingsStore.serverModelKey: 'llama3.2:1b',
      });
      toasts = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_toastChannel, (call) async {
            if (call.method == 'showToast') {
              toasts.add((call.arguments as Map)['msg'] as String);
            }
            return true;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_toastChannel, null);
    });

    Future<Map<String, dynamic>?> search(
      WidgetTester tester,
      BuildContext context,
      _FakeInternet internet,
    ) {
      // The page scraper and the local server use the zone's client. The app
      // shares one search client and one result cache; each test has its own.
      final service = SearchService(
        httpClient: internet.client,
        resultCache: TtlCache(ttl: const Duration(minutes: 10)),
      );
      return searchFromLoadingScreen(
        tester,
        service,
        context,
        query: 'what is dart',
        client: internet.client,
      );
    }

    testWidgets('summarizes with the local server and no Groq key', (
      tester,
    ) async {
      final internet = _FakeInternet();
      final context = await openLoadingScreen(tester);

      final result = await search(tester, context, internet);

      expect(result, isNotNull);
      expect(result!['summary'], 'Summary from the local model.');
      expect(result['query'], 'what is dart');
      expect(
        internet.requests.where((r) => r.url.host == 'api.groq.com'),
        isEmpty,
      );
      final body =
          jsonDecode(internet.chatRequests.single.body) as Map<String, dynamic>;
      final messages = body['messages'] as List<dynamic>;
      final prompt =
          (messages.last as Map<String, dynamic>)['content'] as String;
      expect(prompt, contains('Query: what is dart'));
      expect(prompt, contains('Text of one.example'));
      expect(prompt, contains('Text of two.example'));
      expect(toasts, isEmpty);
    });

    testWidgets('a page that does not load is replaced by its description', (
      tester,
    ) async {
      final internet = _FakeInternet(pageStatus: 503);
      final context = await openLoadingScreen(tester);

      final result = await search(tester, context, internet);

      final results = result!['searchResults'] as List<Map<String, dynamic>>;
      expect(results.first['scrapedContent'], 'About one.');
      expect(internet.chatRequests.single.body, contains('About one.'));
      expect(internet.chatRequests.single.body, isNot(contains('503')));
    });

    testWidgets('a repeated search reuses the cached summary', (tester) async {
      final internet = _FakeInternet();
      final context = await openLoadingScreen(tester);

      await search(tester, context, internet);
      final again = await search(tester, context, internet);

      expect(again!['summary'], 'Summary from the local model.');
      expect(internet.chatRequests, hasLength(1));
    });

    testWidgets('shows the summarizer error and leaves the loading page', (
      tester,
    ) async {
      final internet = _FakeInternet(chatStatus: 404);
      final context = await openLoadingScreen(tester);

      final result = await search(tester, context, internet);
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(toasts.single, contains('model "llama3.2:1b" not found'));
      expect(find.text('loading'), findsNothing);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('asks for the missing key in the app language', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final strings = useLocale('hi');
      final context = await openLoadingScreen(tester);

      final result = await search(tester, context, _FakeInternet());

      expect(result, isNull);
      expect(toasts, [strings.searchMissingApiKey('Brave Search')]);
      expect(toasts.single, contains('Brave Search API कुंजी'));
      expectBackHome();
    });

    testWidgets('reports a failed Brave search in the app language', (
      tester,
    ) async {
      final strings = useLocale('fr');
      final internet = _FakeInternet(braveStatus: 500);
      final context = await openLoadingScreen(tester);

      final result = await search(tester, context, internet);

      expect(result, isNull);
      expect(toasts, [strings.searchHttpError('Brave Search', '500')]);
      expect(toasts.single, contains('a renvoyé une erreur (500)'));
      expectBackHome();
    });
  });
}
