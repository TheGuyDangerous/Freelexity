import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/timeouts.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/google/fake_google.dart';
import '../../../helpers/google/google_fixture.dart';

void main() {
  late FakeGoogle fake;

  setUp(() => fake = FakeGoogle());

  test('reads the next page when the first has too few results', () async {
    final google = fake.service(
      (request) async => html(
        fixture(
          request.url.queryParameters.containsKey('start')
              ? 'web_results.html'
              : 'web_results_basic.html',
        ),
      ),
    );

    final results = await google.search('dart isolates', maxResults: 5);

    expect(fake.requests.map((r) => r.url.queryParameters['start']), [
      null,
      '10',
    ]);
    expect(results, hasLength(5));
    expect(results.first.url, 'https://dart.dev/language/concurrency');
    expect(results.last.url, 'https://docs.flutter.dev/');
  });

  test('stops when there is no next page', () async {
    final google = fake.service((_) async => html(fixture('no_results.html')));

    expect(await google.search('qzxvplk wqmfrt flutter'), isEmpty);
    expect(fake.requests, hasLength(1));
  });

  test('keeps the first page when a later page fails', () async {
    final google = fake.service(
      (request) async => request.url.queryParameters.containsKey('start')
          ? html(fixture('captcha.html'), 429)
          : html(fixture('web_results_basic.html')),
    );

    final results = await google.search('dart isolates', maxResults: 5);

    expect(results, hasLength(3));
  });

  test('keeps the first page when a later page never answers', () async {
    late void Function() endTime;
    final google = fake.service((request) {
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
}
