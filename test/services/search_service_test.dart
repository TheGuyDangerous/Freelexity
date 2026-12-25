import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/google_search_service.dart';
import 'package:freelexity/services/groq_api_service.dart';
import 'package:freelexity/services/search_provider.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

String fixture(String name) =>
    File('test/fixtures/google/$name').readAsStringSync();

class FakeScraper implements WebScraperService {
  @override
  Future<String> scrapeContent(String url) async => 'Content   of\n$url';
}

class FakeGroq implements GroqApiService {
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

  @override
  Future<bool> validateApiKey(String apiKey) async => true;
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
        return http.Response(googlePage, googleStatus,
            headers: {'content-type': 'text/html; charset=utf-8'});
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
        return http.Response(jsonEncode(body), 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      }),
      googleSearchService: google,
      webScraperService: FakeScraper(),
      groqApiService: groq,
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
      imageCache: TtlCache(ttl: const Duration(minutes: 10)),
      showError: errors.add,
    );
  }

  group('provider selection', () {
    test('uses Brave by default with the saved key', () async {
      SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});

      final results = await buildService().search('flutter');

      expect(braveRequests, hasLength(1));
      expect(googleRequests, isEmpty);
      expect(results.map((r) => r['url']), ['https://flutter.dev/', 'https://dart.dev/']);
      expect(results.first['description'], 'Build apps.');
      expect(results.first['provider'], 'brave');
    });

    test('existing useGoogleSearch users get Google and are migrated', () async {
      SharedPreferences.setMockInitialValues({'useGoogleSearch': true});

      final results = await buildService().search('flutter framework');

      expect(googleRequests, hasLength(1));
      expect(braveRequests, isEmpty);
      expect(results, hasLength(SearchService.resultCount));
      expect(results.first['provider'], 'google');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('searchProvider'), 'google');
    });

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
      expect(google.first.keys.toSet(),
          {'title', 'url', 'description', 'date', 'favicon', 'provider'});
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
      await expectLater(buildService().search('flutter'),
          throwsA(isA<SearchMissingApiKeyException>()));

      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('captcha.html');
      googleStatus = 429;
      await expectLater(
        buildService().search('flutter'),
        throwsA(isA<SearchBlockedException>()
            .having((e) => e.reason, 'reason', SearchBlockReason.captcha)),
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
      expect(images.map((i) => i['websiteName']),
          ['docs.flutter.dev', 'wikipedia.org', 'pub.dev']);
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

  group('performSearch', () {
    Future<BuildContext> openLoadingScreen(WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const Text('loading')),
            ),
            child: const Text('home'),
          ),
        ),
      ));
      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
      return tester.element(find.text('loading'));
    }

    /// Searches the way ThreadLoadingScreen does: it closes itself when
    /// performSearch returns null.
    Future<Map<String, dynamic>?> searchFromLoadingScreen(
      WidgetTester tester,
      SearchService service,
      BuildContext context,
    ) async {
      final result = await tester.runAsync(() async {
        final result = await service.performSearch(context, 'flutter');
        if (context.mounted && result == null) Navigator.of(context).pop();
        return result;
      });
      await tester.pumpAndSettle();
      return result;
    }

    void expectBackHome() {
      expect(find.text('loading'), findsNothing);
      expect(find.text('home'), findsOneWidget,
          reason: 'only the loading screen closes, not the screen below it');
    }

    testWidgets('scrapes, summarizes and returns the shared result shape',
        (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      final context = await openLoadingScreen(tester);
      final service = buildService();

      final result = await tester
          .runAsync(() => service.performSearch(context, 'flutter framework'));

      expect(result!['query'], 'flutter framework');
      expect(result['summary'], 'A short answer.');
      final searchResults = result['searchResults'] as List;
      expect(searchResults, hasLength(5));
      expect(searchResults.first['scrapedContent'],
          'Content of https://flutter.dev/');
      expect(groq.query, 'flutter framework');
      expect(groq.content, startsWith('Content of https://flutter.dev/ '));
      expect(errors, isEmpty);
    });

    testWidgets('a Google CAPTCHA closes only the loading screen, with a '
        'clear message', (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('captcha.html');
      googleStatus = 429;
      final context = await openLoadingScreen(tester);

      final result =
          await searchFromLoadingScreen(tester, buildService(), context);

      expect(result, isNull);
      expectBackHome();
      expect(errors, [
        const SearchBlockedException(
          SearchProviderType.google,
          SearchBlockReason.captcha,
        ).userMessage,
      ]);
    });

    testWidgets('the enable-JavaScript page Google serves today does the same',
        (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('enable_javascript.html');
      final context = await openLoadingScreen(tester);

      final result =
          await searchFromLoadingScreen(tester, buildService(), context);

      expect(result, isNull);
      expectBackHome();
      expect(errors.single, contains('full web browsers'));
    });

    testWidgets('a missing Brave key closes only the loading screen',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final context = await openLoadingScreen(tester);

      final result =
          await searchFromLoadingScreen(tester, buildService(), context);

      expect(result, isNull);
      expectBackHome();
      expect(errors.single, contains('Brave Search API key'));
    });

    testWidgets('a failing summary closes only the loading screen',
        (tester) async {
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      groq.failure = Exception('Groq is down');
      final context = await openLoadingScreen(tester);

      final result =
          await searchFromLoadingScreen(tester, buildService(), context);

      expect(result, isNull);
      expectBackHome();
      expect(errors.single, contains('check your internet connection'));
    });

    testWidgets('a failed search never navigates by itself', (tester) async {
      // ThreadScreen runs follow-up searches with its own context; a failure
      // must not close the thread.
      SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
      googlePage = fixture('unusual_traffic.html');
      googleStatus = 403;
      final context = await openLoadingScreen(tester);
      final service = buildService();

      final result =
          await tester.runAsync(() => service.performSearch(context, 'flutter'));
      await tester.pumpAndSettle();

      expect(result, isNull);
      expect(find.text('loading'), findsOneWidget);
      expect(errors.single, contains('unusual traffic'));
    });
  });
}
