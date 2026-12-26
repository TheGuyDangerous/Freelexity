import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../utils/rate_limiter.dart';
import '../../../utils/timeouts.dart';
import 'google_browser.dart';
import 'google_browser_loader.dart';
import 'google_cooldown.dart';
import 'parsing/google_links.dart';
import 'google_page_loader.dart';
import 'google_result_pages.dart';
import 'parsing/google_search_parser.dart';
import '../search_provider.dart';
import 'user_agent_rotator.dart';
import '../../../models/search_result.dart';
import '../search_exceptions.dart';

class GoogleSearchService implements SearchProvider {
  final GooglePageLoader _loader;

  GoogleSearchService._(this._loader);

  factory GoogleSearchService({
    http.Client? client,
    Clock? clock,
    Random? random,
    Sleep? sleep,
    GoogleBrowser browser = const WebViewGoogleBrowser(),
  }) {
    final cooldown = GoogleCooldown(clock ?? DateTime.now);
    return GoogleSearchService._(
      GooglePageLoader(
        client: client ?? http.Client(),
        sleep: sleep ?? Future<void>.delayed,
        rateLimiter: RateLimiter(
          minInterval: const Duration(seconds: 2),
          maxJitter: const Duration(milliseconds: 1500),
          clock: clock,
          random: random,
          sleep: sleep,
        ),
        cooldown: cooldown,
        browser: GoogleBrowserLoader(browser: browser, cooldown: cooldown),
        userAgents: UserAgentRotator(random: random),
      ),
    );
  }

  @override
  SearchProviderType get type => SearchProviderType.google;

  @override
  Future<List<SearchResult>> search(String query, {int maxResults = 5}) async {
    final results = <SearchResult>[];
    try {
      await withTimeLimit(
        searchTimeout,
        (isOver) =>
            readGooglePages(_loader, query, maxResults, results, isOver),
      );
    } on TimeoutException catch (e) {
      if (results.isEmpty) throw SearchNetworkException(type, e);
    }
    debugPrint('Google search found ${results.length} results');
    return List.of(results);
  }

  @override
  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
  }) async {
    final url = googleSearchUrl(query, {'udm': '2'});
    try {
      final page = await withTimeLimit(
        searchTimeout,
        (isOver) => _loader.load(url, parseGoogleImagePage, isOver),
      );
      return page.results.take(maxResults).toList();
    } on TimeoutException catch (e) {
      throw SearchNetworkException(type, e);
    }
  }
}
