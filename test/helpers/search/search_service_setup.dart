import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/google_search_service.dart';
import 'package:freelexity/services/llm/groq/groq_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../google/fake_google.dart';
import 'fake_scraper.dart';
import '../google/google_fixture.dart';
import 'json_replies.dart';
import 'search_service_fakes.dart';

class SearchServiceSetup {
  final List<Uri> braveRequests = [];
  final List<Uri> googleRequests = [];
  final List<String> errors = [];
  final FakeGroq groq = FakeGroq();
  String googlePage = fixture('web_results.html');
  int googleStatus = 200;

  late final Summarizer summarizer = Summarizer(
    createProvider: (_) async => GroqProvider(api: groq),
  );

  SearchService build() => SearchService(
    httpClient: MockClient(_answerBrave),
    googleSearchService: _google(),
    webScraperService: FakeScraper(otherPage: (url) => 'Content   of\n$url'),
    summarizer: summarizer,
    resultCache: TtlCache(ttl: const Duration(minutes: 10)),
    imageCache: TtlCache(ttl: const Duration(minutes: 10)),
    showError: errors.add,
  );

  GoogleSearchService _google() {
    var now = DateTime.utc(2026, 1, 1);
    return GoogleSearchService(
      client: MockClient((request) async {
        googleRequests.add(request.url);
        return html(googlePage, googleStatus);
      }),
      clock: () => now,
      sleep: (duration) async => now = now.add(duration),
      random: SequenceRandom(),
    );
  }

  Future<http.Response> _answerBrave(http.Request request) async {
    braveRequests.add(request.url);
    expect(request.headers['X-Subscription-Token'], 'brave-key');
    return jsonReply(
      request.url.path.endsWith('/images/search')
          ? braveImagesBody
          : braveWebBody,
    );
  }
}
