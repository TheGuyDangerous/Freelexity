import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/google/fake_google.dart';
import '../../../helpers/google/google_fixture.dart';

import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  late FakeGoogle fake;

  setUp(() => fake = FakeGoogle());

  test('backs off on 429 and gives up with a rate limit error', () async {
    final google = fake.service((_) async => html('Too Many Requests', 429));

    await expectLater(
      google.search('flutter'),
      throwsA(isA<SearchRateLimitException>()),
    );
    expect(fake.requests, hasLength(3));
    expect(fake.sleeps, [
      const Duration(seconds: 2),
      const Duration(seconds: 4),
    ]);
  });

  test('recovers from a 503', () async {
    var calls = 0;
    final google = fake.service(
      (_) async => calls++ == 0
          ? html('Unavailable', 503)
          : html(fixture('web_results.html')),
    );

    final results = await google.search('flutter', maxResults: 2);

    expect(results, hasLength(2));
    expect(fake.requests, hasLength(2));
  });

  test('reports network errors after the last attempt', () async {
    final google = fake.service(
      (_) async => throw http.ClientException('offline'),
    );

    await expectLater(
      google.search('flutter'),
      throwsA(isA<SearchNetworkException>()),
    );
    expect(fake.requests, hasLength(3));
  });

  test('does not retry other HTTP errors', () async {
    final google = fake.service((_) async => html('Not found', 404));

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
    expect(fake.requests, hasLength(1));
  });
}
