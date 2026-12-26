import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/search/brave_replies.dart';
import '../../../helpers/search/json_replies.dart';

import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  late FakeBrave server;

  setUp(() => server = FakeBrave());

  test('a missing key fails before any request', () async {
    final provider = server.provider(
      (_) async => jsonReply(webBody),
      apiKey: '  ',
    );

    await expectLater(
      provider.search('flutter'),
      throwsA(isA<SearchMissingApiKeyException>()),
    );
    expect(server.requests, isEmpty);
  });

  test('a rejected key is reported as invalid', () async {
    for (final response in [
      jsonReply({'error': 'unauthorized'}, 401),
      jsonReply({
        'type': 'ErrorResponse',
        'error': {'code': 'SUBSCRIPTION_TOKEN_INVALID', 'status': 422},
      }, 422),
    ]) {
      final provider = server.provider((_) async => response);
      await expectLater(
        provider.search('flutter'),
        throwsA(isA<SearchInvalidApiKeyException>()),
      );
    }
  });

  test('retries 429 with backoff, then reports the rate limit', () async {
    final provider = server.provider((_) async => jsonReply({}, 429));

    await expectLater(
      provider.search('flutter'),
      throwsA(isA<SearchRateLimitException>()),
    );
    expect(server.requests, hasLength(3));
    expect(server.sleeps, [
      const Duration(seconds: 2),
      const Duration(seconds: 4),
    ]);
  });

  for (final status in [429, 500]) {
    test('recovers when a retry after a $status succeeds', () async {
      var calls = 0;
      final provider = server.provider(
        (_) async => calls++ == 0 ? jsonReply({}, status) : jsonReply(webBody),
      );

      expect(await provider.search('flutter'), hasLength(2));
      expect(server.sleeps, [const Duration(seconds: 2)]);
    });
  }

  test('other errors, bad JSON and network failures are typed', () async {
    await expectLater(
      server.provider((_) async => jsonReply({}, 500)).search('q'),
      throwsA(
        isA<SearchHttpException>().having(
          (e) => e.statusCode,
          'statusCode',
          500,
        ),
      ),
    );
    await expectLater(
      server
          .provider((_) async => http.Response('<html>oops</html>', 200))
          .search('q'),
      throwsA(isA<SearchResponseException>()),
    );
    await expectLater(
      server
          .provider((_) async => throw http.ClientException('offline'))
          .search('q'),
      throwsA(isA<SearchNetworkException>()),
    );
  });
}
