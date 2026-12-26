import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/google_browser.dart';
import 'package:freelexity/services/google_search_service.dart';
import 'package:freelexity/services/search_provider.dart';
import 'package:freelexity/utils/timeouts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../helpers/l10n.dart';

String fixture(String name) =>
    File('test/fixtures/google/$name').readAsStringSync();

http.Response html(String body, [int status = 200]) => http.Response(
  body,
  status,
  headers: {'content-type': 'text/html; charset=utf-8'},
);

/// Time that only moves when the code under test sleeps.
class FakeTime {
  DateTime now = DateTime.utc(2026, 1, 1, 12);
  final List<Duration> sleeps = [];

  DateTime clock() => now;

  Future<void> sleep(Duration duration) async {
    sleeps.add(duration);
    now = now.add(duration);
  }
}

/// Returns [ints] in order from nextInt, and 0 from nextDouble (no jitter).
class SequenceRandom implements Random {
  SequenceRandom([this.ints = const [0]]);

  final List<int> ints;
  int _i = 0;

  @override
  int nextInt(int max) => ints[_i++ % ints.length] % max;

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}

void main() {
  late FakeTime time;
  late List<http.Request> requests;

  setUp(() {
    time = FakeTime();
    requests = [];
  });

  GoogleSearchService service(
    Future<http.Response> Function(http.Request request) handler, {
    Random? random,
    GoogleBrowser? browser,
  }) {
    return GoogleSearchService(
      client: MockClient((request) {
        requests.add(request);
        return handler(request);
      }),
      clock: time.clock,
      sleep: time.sleep,
      random: random ?? SequenceRandom(),
      browser: browser ?? _NoBrowser(),
    );
  }

  group('search', () {
    test('returns parsed results and asks for English results', () async {
      final google = service((_) async => html(fixture('web_results.html')));

      final results = await google.search('flutter framework', maxResults: 3);

      expect(results.map((r) => r.title), [
        'Flutter - Build apps for any screen',
        'Flutter documentation',
        'Flutter (software) - Wikipedia',
      ]);
      expect(requests, hasLength(1));
      final url = requests.single.url;
      expect(url.host, 'www.google.com');
      expect(url.path, '/search');
      expect(url.queryParameters, {'q': 'flutter framework', 'hl': 'en'});
    });

    test('reads the next page when the first has too few results', () async {
      final google = service(
        (request) async => html(
          fixture(
            request.url.queryParameters.containsKey('start')
                ? 'web_results.html'
                : 'web_results_basic.html',
          ),
        ),
      );

      final results = await google.search('dart isolates', maxResults: 5);

      expect(requests.map((r) => r.url.queryParameters['start']), [null, '10']);
      expect(results, hasLength(5));
      expect(results.first.url, 'https://dart.dev/language/concurrency');
      expect(results.last.url, 'https://docs.flutter.dev/');
    });

    test('stops when there is no next page', () async {
      final google = service((_) async => html(fixture('no_results.html')));

      expect(await google.search('qzxvplk wqmfrt flutter'), isEmpty);
      expect(requests, hasLength(1));
    });

    test('keeps the first page when a later page fails', () async {
      final google = service(
        (request) async => request.url.queryParameters.containsKey('start')
            ? html(fixture('captcha.html'), 429)
            : html(fixture('web_results_basic.html')),
      );

      final results = await google.search('dart isolates', maxResults: 5);

      expect(results, hasLength(3));
    });

    test('keeps the first page when a later page never answers', () async {
      // The time limit runs out as soon as the second page is requested.
      late void Function() endTime;
      final google = service((request) {
        if (!request.url.queryParameters.containsKey('start')) {
          return Future.value(html(fixture('web_results_basic.html')));
        }
        scheduleMicrotask(endTime);
        return Completer<http.Response>().future;
      });

      final results = await runZoned(
        () => google.search('dart isolates', maxResults: 5),
        zoneSpecification: ZoneSpecification(
          createTimer: (self, parent, zone, duration, callback) {
            if (duration == searchTimeout) endTime = callback;
            return parent.createTimer(zone, duration, callback);
          },
        ),
      );

      expect(results, hasLength(3));
    });
  });

  group('rate limiting and user agents', () {
    test('spaces consecutive requests at least two seconds apart', () async {
      final google = service((_) async => html(fixture('web_results.html')));

      await google.search('first', maxResults: 1);
      await google.search('second', maxResults: 1);

      expect(time.sleeps, [const Duration(seconds: 2)]);
    });

    test('rotates user agents and never repeats one back to back', () async {
      // The random source picks index 0 twice; the rotator must move on.
      final google = service(
        (_) async => html(fixture('web_results.html')),
        random: SequenceRandom([0, 0, 2]),
      );

      for (final query in ['a', 'b', 'c']) {
        await google.search(query, maxResults: 1);
      }

      final agents = requests.map((r) => r.headers['User-Agent']).toList();
      expect(agents, [
        UserAgentRotator.defaultUserAgents[0],
        UserAgentRotator.defaultUserAgents[1],
        UserAgentRotator.defaultUserAgents[2],
      ]);
      expect(requests.first.headers['Accept-Language'], startsWith('en-US'));
    });

    test('asks for results in the app language', () async {
      useLocale('es');
      final google = GoogleSearchService(
        client: MockClient((request) async {
          requests.add(request);
          return html(fixture('web_results.html'));
        }),
        sleep: (_) async {},
      );

      await google.search('velocidad del jaguar', maxResults: 1);

      expect(requests.single.url.queryParameters['hl'], 'es');
      expect(
        requests.single.headers['Accept-Language'],
        'es-ES,es;q=0.9,en;q=0.8',
      );
    });
  });

  group('blocked pages', () {
    test(
      'a CAPTCHA fails at once, then pauses Google for the cooldown',
      () async {
        var body = html(fixture('captcha.html'), 429);
        final google = service((_) async => body);

        await expectLater(
          google.search('flutter'),
          throwsA(
            isA<SearchBlockedException>()
                .having((e) => e.reason, 'reason', SearchBlockReason.captcha)
                .having(
                  (e) => e.provider,
                  'provider',
                  SearchProviderType.google,
                ),
          ),
        );
        expect(requests, hasLength(1), reason: 'no retries on a CAPTCHA');

        await expectLater(
          google.searchImages('flutter'),
          throwsA(isA<SearchBlockedException>()),
        );
        expect(requests, hasLength(1), reason: 'cooldown skips the network');

        time.now = time.now.add(const Duration(minutes: 5));
        body = html(fixture('web_results.html'));
        expect(await google.search('flutter', maxResults: 1), hasLength(1));
        expect(requests, hasLength(2));
      },
    );

    test('unusual traffic pages are reported as such', () async {
      final google = service(
        (_) async => html(fixture('unusual_traffic.html'), 403),
      );

      await expectLater(
        google.search('flutter'),
        throwsA(
          isA<SearchBlockedException>().having(
            (e) => e.reason,
            'reason',
            SearchBlockReason.unusualTraffic,
          ),
        ),
      );
    });

    test(
      'consent and enable-JavaScript pages pause Google for a minute',
      () async {
        var body = html(fixture('consent.html'));
        final google = service((_) async => body);

        await expectLater(
          google.search('flutter'),
          throwsA(
            isA<SearchBlockedException>().having(
              (e) => e.reason,
              'reason',
              SearchBlockReason.consent,
            ),
          ),
        );
        await expectLater(
          google.search('flutter'),
          throwsA(
            isA<SearchBlockedException>().having(
              (e) => e.reason,
              'reason',
              SearchBlockReason.consent,
            ),
          ),
        );
        expect(requests, hasLength(1), reason: 'the retry did not call Google');

        time.now = time.now.add(const Duration(minutes: 1));
        body = html(fixture('enable_javascript.html'));
        await expectLater(
          google.search('flutter'),
          throwsA(
            isA<SearchBlockedException>().having(
              (e) => e.reason,
              'reason',
              SearchBlockReason.unsupportedClient,
            ),
          ),
        );
        expect(requests, hasLength(2));
      },
    );
  });

  group('browser fallback', () {
    test('loads a page that wants JavaScript in the browser', () async {
      final browser = _FakeBrowser(fixture('web_results.html'));
      final google = service(
        (_) async => html(fixture('enable_javascript.html')),
        browser: browser,
      );

      final results = await google.search('flutter framework', maxResults: 2);

      expect(results.map((r) => r.title), [
        'Flutter - Build apps for any screen',
        'Flutter documentation',
      ]);
      expect(requests, hasLength(1));
      expect(browser.urls.single.queryParameters['q'], 'flutter framework');
      expect(browser.acceptLanguages.single, 'en-US,en;q=0.9');
    });

    test('also for "browser not supported" pages and image search', () async {
      final browser = _FakeBrowser(fixture('image_results.html'));
      final google = service(
        (_) async => html(fixture('unsupported_browser.html')),
        browser: browser,
      );

      final images = await google.searchImages('flutter logo');

      expect(images, isNotEmpty);
      expect(browser.urls.single.queryParameters['udm'], '2');
    });

    test('goes to the browser first once Google wanted it', () async {
      final browser = _FakeBrowser(fixture('web_results.html'));
      final google = service(
        (_) async => html(fixture('enable_javascript.html')),
        browser: browser,
      );

      await google.search('flutter', maxResults: 1);
      await google.search('dart', maxResults: 1);

      expect(requests, hasLength(1), reason: 'no second refused request');
      expect(browser.urls.map((u) => u.queryParameters['q']), [
        'flutter',
        'dart',
      ]);
    });

    test('says Google wants a browser when the browser fails', () async {
      final google = service(
        (_) async => html(fixture('enable_javascript.html')),
        browser: _FakeBrowser(null),
      );

      await expectLater(
        google.search('flutter'),
        throwsA(
          isA<SearchBlockedException>().having(
            (e) => e.reason,
            'reason',
            SearchBlockReason.unsupportedClient,
          ),
        ),
      );
    });

    test('reports a CAPTCHA the browser gets', () async {
      final google = service(
        (_) async => html(fixture('enable_javascript.html')),
        browser: _FakeBrowser(fixture('captcha.html')),
      );

      await expectLater(
        google.search('flutter'),
        throwsA(
          isA<SearchBlockedException>().having(
            (e) => e.reason,
            'reason',
            SearchBlockReason.captcha,
          ),
        ),
      );
    });

    test('is not asked for pages Google answered over HTTP', () async {
      final browser = _FakeBrowser(fixture('web_results.html'));
      final google = service(
        (_) async => html(fixture('consent.html')),
        browser: browser,
      );

      await expectLater(
        google.search('flutter'),
        throwsA(isA<SearchBlockedException>()),
      );
      expect(
        browser.urls,
        isEmpty,
        reason: 'a consent page is no JavaScript problem',
      );
    });
  });

  group('retries', () {
    test('backs off on 429 and gives up with a rate limit error', () async {
      final google = service((_) async => html('Too Many Requests', 429));

      await expectLater(
        google.search('flutter'),
        throwsA(isA<SearchRateLimitException>()),
      );
      expect(requests, hasLength(3));
      expect(time.sleeps, [
        const Duration(seconds: 2),
        const Duration(seconds: 4),
      ]);
    });

    test('recovers from a 503', () async {
      var calls = 0;
      final google = service(
        (_) async => calls++ == 0
            ? html('Unavailable', 503)
            : html(fixture('web_results.html')),
      );

      final results = await google.search('flutter', maxResults: 2);

      expect(results, hasLength(2));
      expect(requests, hasLength(2));
    });

    test('reports network errors after the last attempt', () async {
      final google = service(
        (_) async => throw http.ClientException('offline'),
      );

      await expectLater(
        google.search('flutter'),
        throwsA(isA<SearchNetworkException>()),
      );
      expect(requests, hasLength(3));
    });

    test('does not retry other HTTP errors', () async {
      final google = service((_) async => html('Not found', 404));

      await expectLater(
        google.search('flutter'),
        throwsA(
          isA<SearchHttpException>().having(
            (e) => e.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
      expect(requests, hasLength(1));
    });
  });

  group('searchImages', () {
    test('asks Google Images and limits the results', () async {
      final google = service((_) async => html(fixture('image_results.html')));

      final images = await google.searchImages('flutter logo', maxResults: 2);

      expect(requests.single.url.queryParameters, {
        'q': 'flutter logo',
        'hl': 'en',
        'udm': '2',
      });
      expect(images.map((i) => i.websiteName), [
        'docs.flutter.dev',
        'wikipedia.org',
      ]);
    });
  });

  group('UserAgentRotator', () {
    test('rejects an empty list', () {
      expect(() => UserAgentRotator(userAgents: const []), throwsArgumentError);
    });

    test('a single agent is reused', () {
      final rotator = UserAgentRotator(userAgents: const ['only']);
      expect([rotator.next(), rotator.next()], ['only', 'only']);
    });

    test('follows the random source', () {
      final rotator = UserAgentRotator(
        userAgents: const ['a', 'b', 'c'],
        random: SequenceRandom([2, 1, 1]),
      );
      expect([rotator.next(), rotator.next(), rotator.next()], ['c', 'b', 'c']);
    });
  });
}

/// A browser that answers every page with [page], or fails with null.
class _FakeBrowser implements GoogleBrowser {
  _FakeBrowser(this.page);

  final String? page;
  final List<Uri> urls = [];
  final List<String> acceptLanguages = [];

  @override
  Future<String?> load(
    Uri url, {
    required String acceptLanguage,
    required Duration timeout,
  }) async {
    urls.add(url);
    acceptLanguages.add(acceptLanguage);
    return page;
  }
}

/// No browser, as in an app without a WebView.
class _NoBrowser implements GoogleBrowser {
  @override
  Future<String?> load(
    Uri url, {
    required String acceptLanguage,
    required Duration timeout,
  }) async => null;
}
