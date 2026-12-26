import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/brave_search_provider.dart';
import 'package:freelexity/services/search_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../helpers/l10n.dart';

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

const webBody = {
  'type': 'search',
  'web': {
    'type': 'search',
    'results': [
      {
        'title': 'Flutter - Build apps for any screen',
        'url': 'https://flutter.dev/',
        'description': '<strong>Flutter</strong> transforms the app development process &amp; more.',
        'age': 'November 12, 2026',
        'meta_url': {'hostname': 'flutter.dev'},
      },
      {
        'title': 'Dart',
        'url': 'https://dart.dev/',
        'description': 'Dart is a client-optimized language.',
      },
      {'title': 'No URL here', 'description': 'skipped'},
    ],
  },
};

const imagesBody = {
  'type': 'images',
  'results': [
    {
      'title': 'Flutter logo',
      'source': 'docs.flutter.dev',
      'thumbnail': {'src': 'https://imgs.search.brave.com/flutter.png'},
      'meta_url': {'favicon': 'https://imgs.search.brave.com/favicon.png'},
    },
    {
      'title': 'No thumbnail',
      'source': 'example.com',
      'thumbnail': {'src': ''},
    },
    {
      'title': 'Dart logo',
      'thumbnail': {'src': 'https://imgs.search.brave.com/dart.png'},
      'favicon': 'https://dart.dev/favicon.ico',
    },
  ],
};

void main() {
  late List<http.Request> requests;
  late List<Duration> sleeps;

  setUp(() {
    requests = [];
    sleeps = [];
  });

  BraveSearchProvider brave(
    Future<http.Response> Function(http.Request request) handler, {
    String apiKey = 'test-key',
  }) {
    return BraveSearchProvider(
      apiKey: apiKey,
      client: MockClient((request) {
        requests.add(request);
        return handler(request);
      }),
      sleep: (duration) async => sleeps.add(duration),
    );
  }

  group('search', () {
    test(
      'sends the key and an encoded query, returns plain-text results',
      () async {
        final provider = brave((_) async => jsonResponse(webBody));

        final results = await provider.search('flutter & dart?', maxResults: 5);

        final request = requests.single;
        expect(request.url.host, 'api.search.brave.com');
        expect(request.url.path, '/res/v1/web/search');
        expect(request.url.queryParameters, {
          'q': 'flutter & dart?',
          'count': '5',
          'search_lang': 'en',
        });
        expect(request.headers['X-Subscription-Token'], 'test-key');

        expect(results.map((r) => r.toMap()).first, {
          'title': 'Flutter - Build apps for any screen',
          'url': 'https://flutter.dev/',
          'description':
              'Flutter transforms the app development process & more.',
          'date': 'November 12, 2026',
          'favicon':
              'https://www.google.com/s2/favicons?domain=flutter.dev&sz=64',
          'provider': 'brave',
        });
        expect(results.map((r) => r.url), [
          'https://flutter.dev/',
          'https://dart.dev/',
        ]);
      },
    );

    test('asks for results in the app language', () async {
      useLocale('hi');
      final provider = brave((_) async => jsonResponse(webBody));

      await provider.search('ताज महल');
      await provider.searchImages('ताज महल');

      expect(requests.map((r) => r.url.queryParameters['search_lang']), [
        'hi',
        'hi',
      ]);
    });

    test('a response without web results is an empty list', () async {
      final provider = brave((_) async => jsonResponse({'type': 'search'}));
      expect(await provider.search('nothing'), isEmpty);
    });

    test('a missing key fails before any request', () async {
      final provider = brave((_) async => jsonResponse(webBody), apiKey: '  ');

      await expectLater(
        provider.search('flutter'),
        throwsA(isA<SearchMissingApiKeyException>()),
      );
      expect(requests, isEmpty);
    });

    test('a rejected key is reported as invalid', () async {
      for (final response in [
        jsonResponse({'error': 'unauthorized'}, 401),
        jsonResponse({
          'type': 'ErrorResponse',
          'error': {'code': 'SUBSCRIPTION_TOKEN_INVALID', 'status': 422},
        }, 422),
      ]) {
        final provider = brave((_) async => response);
        await expectLater(
          provider.search('flutter'),
          throwsA(isA<SearchInvalidApiKeyException>()),
        );
      }
    });

    test('retries 429 with backoff, then reports the rate limit', () async {
      final provider = brave((_) async => jsonResponse({}, 429));

      await expectLater(
        provider.search('flutter'),
        throwsA(isA<SearchRateLimitException>()),
      );
      expect(requests, hasLength(3));
      expect(sleeps, [const Duration(seconds: 2), const Duration(seconds: 4)]);
    });

    for (final status in [429, 500]) {
      test('recovers when a retry after a $status succeeds', () async {
        var calls = 0;
        final provider = brave(
          (_) async =>
              calls++ == 0 ? jsonResponse({}, status) : jsonResponse(webBody),
        );

        expect(await provider.search('flutter'), hasLength(2));
        expect(sleeps, [const Duration(seconds: 2)]);
      });
    }

    test('other errors, bad JSON and network failures are typed', () async {
      await expectLater(
        brave((_) async => jsonResponse({}, 500)).search('q'),
        throwsA(
          isA<SearchHttpException>().having(
            (e) => e.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
      await expectLater(
        brave((_) async => http.Response('<html>oops</html>', 200)).search('q'),
        throwsA(isA<SearchResponseException>()),
      );
      await expectLater(
        brave((_) async => throw http.ClientException('offline')).search('q'),
        throwsA(isA<SearchNetworkException>()),
      );
    });
  });

  group('searchImages', () {
    test(
      'maps thumbnails, sources and favicons like the thread screen did',
      () async {
        final provider = brave((_) async => jsonResponse(imagesBody));

        final images = await provider.searchImages('flutter logo');

        expect(requests.single.url.path, '/res/v1/images/search');
        expect(images.map((i) => i.toMap()), [
          {
            'url': 'https://imgs.search.brave.com/flutter.png',
            'websiteName': 'docs.flutter.dev',
            'favicon': 'https://imgs.search.brave.com/favicon.png',
          },
          {
            'url': 'https://imgs.search.brave.com/dart.png',
            // The image viewer names it, in the app's language.
            'websiteName': null,
            'favicon': 'https://dart.dev/favicon.ico',
          },
        ]);
      },
    );
  });

  group('validateApiKey', () {
    test('true only when Brave answers 200', () async {
      expect(
        await brave((_) async => jsonResponse(webBody)).validateApiKey(),
        isTrue,
      );
      expect(
        await brave((_) async => jsonResponse({}, 401)).validateApiKey(),
        isFalse,
      );
      expect(
        await brave(
          (_) async => jsonResponse(webBody),
          apiKey: '',
        ).validateApiKey(),
        isFalse,
      );
    });
  });
}
