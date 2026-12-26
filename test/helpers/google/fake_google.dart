import 'dart:math';

import 'package:freelexity/services/search/google/google_browser.dart';
import 'package:freelexity/services/search/google/google_search_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response html(String body, [int status = 200]) => http.Response(
  body,
  status,
  headers: {'content-type': 'text/html; charset=utf-8'},
);

class FakeGoogle {
  final List<http.Request> requests = [];
  final List<Duration> sleeps = [];
  DateTime now = DateTime.utc(2026, 1, 1, 12);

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
      clock: () => now,
      sleep: (duration) async {
        sleeps.add(duration);
        now = now.add(duration);
      },
      random: random ?? SequenceRandom(),
      browser: browser ?? FakeBrowser(null),
    );
  }
}

class FakeBrowser implements GoogleBrowser {
  final String? page;
  final List<Uri> urls = [];
  final List<String> acceptLanguages = [];

  FakeBrowser(this.page);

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

class SequenceRandom implements Random {
  final List<int> ints;
  int _next = 0;

  SequenceRandom([this.ints = const [0]]);

  @override
  int nextInt(int max) => ints[_next++ % ints.length] % max;

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}
