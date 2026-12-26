import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/web_scraper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _cases = <(String, int, Future<void> Function())>[
  (
    'reading a web page',
    8,
    () => WebScraperService().scrapeContent('https://example.com'),
  ),
];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (name, seconds, request) in _cases) {
    test('$name ends after $seconds seconds without an answer', () {
      fakeAsync((async) {
        var sent = false;
        var ended = false;
        http.runWithClient(
          () async {
            try {
              await request();
            } catch (_) {}
            ended = true;
          },
          () => MockClient((_) {
            sent = true;
            return Completer<http.Response>().future;
          }),
        );
        async.elapse(Duration(seconds: seconds - 1));
        expect(sent, isTrue);
        expect(ended, isFalse);

        async.elapse(const Duration(seconds: 2));
        expect(ended, isTrue);
      });
    });
  }
}
