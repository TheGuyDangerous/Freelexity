import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../utils/rate_limiter.dart';
import '../utils/timeouts.dart';
import '../utils/search_language.dart';
import 'google_browser.dart';
import 'google_search_parser.dart';
import 'search_provider.dart';

/// Picks a browser user agent for each request, never the same one twice in
/// a row, so requests do not all carry one fingerprint.
class UserAgentRotator {
  UserAgentRotator({List<String>? userAgents, Random? random})
      : _userAgents = List.unmodifiable(userAgents ?? defaultUserAgents),
        _random = random ?? Random() {
    if (_userAgents.isEmpty) {
      throw ArgumentError.value(userAgents, 'userAgents', 'must not be empty');
    }
  }

  static const defaultUserAgents = [
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Safari/537.36 Edg/143.0.0.0',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.6 Safari/605.1.15',
    'Mozilla/5.0 (X11; Linux x86_64; rv:146.0) Gecko/20100101 Firefox/146.0',
  ];

  final List<String> _userAgents;
  final Random _random;
  int? _lastIndex;

  String next() {
    var index = _random.nextInt(_userAgents.length);
    if (index == _lastIndex && _userAgents.length > 1) {
      index = (index + 1) % _userAgents.length;
    }
    _lastIndex = index;
    return _userAgents[index];
  }
}

/// Google results scraped from the regular search pages.
///
/// Requests are spaced out by a [RateLimiter] with jitter, rotate user
/// agents, and retry with exponential backoff on 429 and 5xx. When Google
/// answers with a CAPTCHA, consent or "enable JavaScript" page the search
/// fails with a [SearchBlockedException], and further searches fail
/// straight away without calling Google: for [blockCooldown] after a
/// CAPTCHA or "unusual traffic" page (so the block is not made worse), and
/// for [interstitialCooldown] after a consent or "enable JavaScript" page
/// (which will not go away on a quick retry either).
///
/// A search ends after [searchTimeout], waits and retries included, with the
/// results found by then.
class GoogleSearchService implements SearchProvider {
  GoogleSearchService({
    http.Client? client,
    Clock? clock,
    Random? random,
    Sleep? sleep,
    RateLimiter? rateLimiter,
    UserAgentRotator? userAgents,
    String Function()? language,
    String Function()? acceptLanguage,
    GoogleBrowser? browser,
    this.browserTimeout = const Duration(seconds: 10),
    this.maxRetries = 3,
    this.maxPages = 2,
    this.blockCooldown = const Duration(minutes: 5),
    this.interstitialCooldown = const Duration(minutes: 1),
  })  : _client = client ?? http.Client(),
        _clock = clock ?? DateTime.now,
        _sleep = sleep ?? _realSleep,
        _rateLimiter = rateLimiter ??
            RateLimiter(
              minInterval: const Duration(seconds: 2),
              maxJitter: const Duration(milliseconds: 1500),
              clock: clock,
              random: random,
              sleep: sleep,
            ),
        _userAgents = userAgents ?? UserAgentRotator(random: random),
        _language = language ?? SearchLanguage.code,
        _acceptLanguage = acceptLanguage ?? SearchLanguage.acceptLanguage,
        _browser = browser ?? const WebViewGoogleBrowser();

  static const _host = 'www.google.com';

  final http.Client _client;
  final Clock _clock;
  final Sleep _sleep;
  final RateLimiter _rateLimiter;
  final UserAgentRotator _userAgents;

  /// Google's `hl` and the `Accept-Language` header: the app's language, so
  /// results lean towards it. Interstitial pages are recognised by their
  /// forms and help links too, which do not depend on the language.
  final String Function() _language;
  final String Function() _acceptLanguage;

  /// Loads the pages Google keeps from plain HTTP clients ("turn on
  /// JavaScript", "browser not supported") in a browser engine instead.
  final GoogleBrowser _browser;

  /// How long one page may take in the browser.
  final Duration browserTimeout;

  /// Set once Google wanted a browser: later pages go to the browser first
  /// instead of being refused over HTTP again.
  bool _needsBrowser = false;

  /// Attempts per page before giving up on 429, 5xx or network errors.
  final int maxRetries;

  /// Result pages to read at most when the first has too few results.
  final int maxPages;
  final Duration blockCooldown;
  final Duration interstitialCooldown;

  DateTime? _blockedUntil;
  SearchBlockReason? _blockReason;

  @override
  SearchProviderType get type => SearchProviderType.google;

  @override
  Future<List<SearchResult>> search(String query, {int maxResults = 5}) async {
    final results = <SearchResult>[];
    try {
      await withTimeLimit(searchTimeout,
          (isOver) => _readPages(query, maxResults, results, isOver));
    } on TimeoutException catch (e) {
      if (results.isEmpty) throw SearchNetworkException(type, e);
    }
    debugPrint('Google search found ${results.length} results');
    return List.of(results);
  }

  /// Adds up to [maxResults] results to [results], page after page.
  Future<void> _readPages(
    String query,
    int maxResults,
    List<SearchResult> results,
    bool Function() isOver,
  ) async {
    final seen = <String>{};

    for (var page = 0; page < maxPages && results.length < maxResults; page++) {
      final GoogleWebPage webPage;
      try {
        webPage = await _load(
          Uri.https(_host, '/search', {
            'q': query,
            'hl': _language(),
            if (page > 0) 'start': '${page * 10}',
          }),
          (html) => compute(_parseWebPage, html),
          (parsed) => parsed.blockReason,
          isOver,
        );
      } on SearchException {
        // A later page failing should not throw away the first one.
        if (results.isNotEmpty) break;
        rethrow;
      }

      for (final result in webPage.results) {
        if (results.length >= maxResults) break;
        if (seen.add(result.url)) results.add(result);
      }
      if (!webPage.hasNextPage) break;
    }
  }

  @override
  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
  }) async {
    try {
      final imagePage = await withTimeLimit(
        searchTimeout,
        (isOver) => _load(
          Uri.https(
              _host, '/search', {'q': query, 'hl': _language(), 'udm': '2'}),
          (html) => compute(_parseImagePage, html),
          (parsed) => parsed.blockReason,
          isOver,
        ),
      );
      return imagePage.results.take(maxResults).toList();
    } on TimeoutException catch (e) {
      throw SearchNetworkException(type, e);
    }
  }

  /// Fetches [url] and parses the body with [parse] (off the UI isolate),
  /// retrying 429, 5xx and network errors with exponential backoff, until
  /// [isOver].
  Future<P> _load<P>(
    Uri url,
    Future<P> Function(String html) parse,
    SearchBlockReason? Function(P page) blockReasonOf,
    bool Function() isOver,
  ) async {
    _throwIfCoolingDown();

    if (_needsBrowser) {
      await _rateLimiter.acquire();
      if (isOver()) throw SearchNetworkException(type);
      final page = await _loadInBrowser(url, parse, blockReasonOf);
      if (page != null) return page;
    }

    for (var attempt = 1;; attempt++) {
      await _rateLimiter.acquire();
      if (isOver()) throw SearchNetworkException(type);

      final http.Response response;
      try {
        response = await _client.get(url, headers: _headers());
      } on Exception catch (e) {
        if (attempt >= maxRetries) throw SearchNetworkException(type, e);
        await _backoff(attempt);
        continue;
      }

      // Google's CAPTCHA arrives with a 429, so look at the page before
      // deciding whether a retry makes sense.
      final page = await parse(response.body);
      final blockReason = blockReasonOf(page);
      if (blockReason == SearchBlockReason.unsupportedClient && !isOver()) {
        debugPrint('Google wants a browser; loading the page in a WebView');
        final browserPage = await _loadInBrowser(url, parse, blockReasonOf);
        if (browserPage != null) {
          _needsBrowser = true;
          return browserPage;
        }
      }
      if (blockReason != null) {
        debugPrint('Google served a ${blockReason.name} page');
        _startCooldown(blockReason);
        throw SearchBlockedException(type, blockReason);
      }

      final status = response.statusCode;
      if (status == 200) return page;

      final retryable = status == 429 || status >= 500;
      if (!retryable) throw SearchHttpException(type, status);
      if (attempt >= maxRetries) {
        throw status == 429
            ? SearchRateLimitException(type)
            : SearchHttpException(type, status);
      }
      await _backoff(attempt);
    }
  }

  /// [url] from the browser, or null when it cannot load it. A CAPTCHA or
  /// consent page in the browser is thrown like one over HTTP.
  Future<P?> _loadInBrowser<P>(
    Uri url,
    Future<P> Function(String html) parse,
    SearchBlockReason? Function(P page) blockReasonOf,
  ) async {
    final html = await _browser.load(url,
        acceptLanguage: _acceptLanguage(), timeout: browserTimeout);
    if (html == null) return null;
    final page = await parse(html);
    final blockReason = blockReasonOf(page);
    if (blockReason == null) return page;
    // The browser got no further than plain HTTP.
    if (blockReason == SearchBlockReason.unsupportedClient) return null;
    debugPrint('Google served the browser a ${blockReason.name} page');
    _startCooldown(blockReason);
    throw SearchBlockedException(type, blockReason);
  }

  Map<String, String> _headers() => {
        'User-Agent': _userAgents.next(),
        'Accept':
            'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
        'Accept-Language': _acceptLanguage(),
        'DNT': '1',
        'Upgrade-Insecure-Requests': '1',
        'Sec-Fetch-Dest': 'document',
        'Sec-Fetch-Mode': 'navigate',
        'Sec-Fetch-Site': 'none',
        'Sec-Fetch-User': '?1',
      };

  Future<void> _backoff(int attempt) =>
      _sleep(Duration(seconds: pow(2, attempt).toInt()));

  void _startCooldown(SearchBlockReason reason) {
    final cooldown = switch (reason) {
      SearchBlockReason.captcha ||
      SearchBlockReason.unusualTraffic =>
        blockCooldown,
      SearchBlockReason.consent ||
      SearchBlockReason.unsupportedClient =>
        interstitialCooldown,
    };
    _blockReason = reason;
    _blockedUntil = _clock().add(cooldown);
  }

  void _throwIfCoolingDown() {
    final until = _blockedUntil;
    final reason = _blockReason;
    if (until == null || reason == null) return;
    if (_clock().isBefore(until)) throw SearchBlockedException(type, reason);
    _blockedUntil = null;
    _blockReason = null;
  }
}

Future<void> _realSleep(Duration duration) => Future<void>.delayed(duration);

GoogleWebPage _parseWebPage(String html) => parseGoogleWebPage(html);

GoogleImagePage _parseImagePage(String html) => parseGoogleImagePage(html);
