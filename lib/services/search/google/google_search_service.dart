import 'dart:async';
import 'dart:math';

import '../../../models/search_result.dart';
import '../../../utils/one_at_a_time.dart';
import '../../../utils/rate_limiter.dart';
import '../search_exceptions.dart';
import '../search_provider.dart';
import 'google_browser.dart';
import 'google_checks.dart';
import 'google_links.dart';
import 'google_page.dart';
import 'google_page_reader.dart';
import 'google_result.dart';
import 'web_view_google_browser.dart';

class GoogleSearchService implements SearchProvider {
  final GoogleBrowser browser;
  late final GoogleChecks checks = GoogleChecks(browser);
  late final GooglePageReader _reader;
  final RateLimiter _rateLimiter;
  final OneAtATime _queue = OneAtATime();
  bool _isWarm = false;
  int _questions = 0;

  GoogleSearchService({
    GoogleBrowser? browser,
    Clock clock = DateTime.now,
    Random? random,
    Sleep sleep = Future<void>.delayed,
  }) : browser = browser ?? WebViewGoogleBrowser(),
       _rateLimiter = RateLimiter(
         minInterval: const Duration(seconds: 2),
         maxJitter: const Duration(milliseconds: 1500),
         clock: clock,
         random: random,
         sleep: sleep,
       ) {
    _reader = GooglePageReader(this.browser, checks, clock, sleep);
  }

  @override
  SearchProviderType get type => SearchProviderType.google;

  Future<void> warmUp() async {
    if (_isWarm) return;
    _isWarm = true;
    try {
      await browser.open(googleStartPage);
    } on Object {
      return;
    }
  }

  @override
  Future<List<SearchResult>> search(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  }) async {
    _isWarm = true;
    _questions++;
    final address = googleSearchUrl(query);
    final page = await _read(address, 'results', maxResults, isCancelled);
    return page.results.take(maxResults).map(googleSearchResult).toList();
  }

  @override
  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  }) async {
    final question = _questions;
    bool isOver() => isCancelled() || question != _questions;

    await _rateLimiter.wait();
    final address = googleSearchUrl(query, forImages: true);
    final page = await _read(address, 'images', maxResults, isOver);
    return page.results.take(maxResults).map(googleImageResult).toList();
  }

  Future<GooglePage> _read(
    Uri address,
    String scriptName,
    int wanted,
    IsCancelled isCancelled,
  ) {
    final timesLeft = checks.timesLeft;
    return _queue.run(() async {
      if (checks.timesLeft != timesLeft) {
        throw SearchCheckLeftException(type);
      }
      if (isCancelled()) throw const SearchCancelledException();
      if (scriptName == 'results') await _rateLimiter.acquire();
      final page = await _reader.read(
        address,
        scriptName,
        wanted: wanted,
        isCancelled: isCancelled,
      );
      if (page.hasUnknownLayout) throw SearchLayoutException(type);
      return page;
    });
  }
}
