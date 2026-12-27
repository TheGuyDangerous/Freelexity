import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../models/search_result.dart';
import '../../../utils/one_at_a_time.dart';
import '../../../utils/rate_limiter.dart';
import '../../../utils/ttl_cache.dart';
import '../search_exceptions.dart';
import '../search_provider.dart';
import 'google_browser.dart';
import 'google_checks.dart';
import 'google_page.dart';
import 'google_page_reader.dart';
import 'google_rate_limiter.dart';
import 'google_request.dart';
import 'google_result.dart';
import 'web_view_google_browser.dart';

class GoogleSearchService implements SearchProvider {
  final GoogleBrowser browser;
  late final GoogleChecks checks = GoogleChecks(browser);
  late final GooglePageReader _reader;
  final RateLimiter _rateLimiter;
  final OneAtATime _queue = OneAtATime();
  final TtlCache<String, List<String>> _peopleAsk = TtlCache(
    ttl: const Duration(minutes: 10),
  );
  int _questions = 0;

  GoogleSearchService({
    GoogleBrowser? browser,
    Clock clock = DateTime.now,
    Random? random,
    Sleep sleep = Future<void>.delayed,
  }) : browser = browser ?? WebViewGoogleBrowser(),
       _rateLimiter = googleRateLimiter(clock, random, sleep) {
    _reader = GooglePageReader(this.browser, checks, clock, sleep);
  }

  @override
  SearchProviderType get type => SearchProviderType.google;

  Future<void> warmUp() => _reader.warmUp();

  @override
  Future<List<SearchResult>> search(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
    ValueChanged<List<SearchResult>>? onFound,
  }) async {
    _questions++;
    final page = await _read(
      GoogleRequest.results(
        query,
        wanted: maxResults,
        isCancelled: isCancelled,
        onPage: (page) => onFound?.call(googleSearchResults(page, maxResults)),
      ),
    );
    _peopleAsk.set(query, page.questions);
    return googleSearchResults(page, maxResults);
  }

  @override
  List<String> questionsAbout(String query) =>
      _peopleAsk.get(query) ?? const [];

  @override
  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  }) async {
    final question = _questions;
    bool isOver() => isCancelled() || question != _questions;

    await _rateLimiter.wait();
    final page = await _read(
      GoogleRequest.images(query, wanted: maxResults, isCancelled: isOver),
    );
    return page.results.take(maxResults).map(googleImageResult).toList();
  }

  Future<GooglePage> _read(GoogleRequest request) {
    final timesLeft = checks.timesLeft;
    return _queue.run(() async {
      if (checks.timesLeft != timesLeft) {
        throw SearchCheckLeftException(type);
      }
      if (request.isCancelled()) throw const SearchCancelledException();
      if (request.scriptName == 'results') await _rateLimiter.acquire();
      final page = await _reader.read(request);
      if (page.hasUnknownLayout) throw SearchLayoutException(type);
      return page;
    });
  }
}
