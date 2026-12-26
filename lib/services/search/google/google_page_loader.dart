import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../utils/rate_limiter.dart';
import '../../../utils/timeouts.dart';
import 'google_browser_loader.dart';
import 'google_cooldown.dart';
import 'google_headers.dart';
import 'google_pages.dart';
import 'user_agent_rotator.dart';
import '../../../models/search_result.dart';
import '../search_exceptions.dart';

class GooglePageLoader {
  static const SearchProviderType _google = SearchProviderType.google;
  static const int _maxRetries = 3;

  final http.Client client;
  final Sleep sleep;
  final RateLimiter rateLimiter;
  final GoogleCooldown cooldown;
  final GoogleBrowserLoader browser;
  final UserAgentRotator userAgents;

  bool _needsBrowser = false;

  GooglePageLoader({
    required this.client,
    required this.sleep,
    required this.rateLimiter,
    required this.cooldown,
    required this.browser,
    required this.userAgents,
  });

  Future<P> load<P extends GooglePage>(
    Uri url,
    P Function(String html) parse,
    bool Function() isOver,
  ) async {
    cooldown.throwIfActive();
    if (_needsBrowser) {
      await _waitForTurn(isOver);
      final page = await browser.load(url, parse);
      if (page != null) return page;
    }

    for (var attempt = 1; ; attempt++) {
      await _waitForTurn(isOver);
      final http.Response response;
      try {
        response = await client.get(
          url,
          headers: googleHeaders(userAgents.next()),
        );
      } on Exception catch (e) {
        if (attempt >= _maxRetries) throw SearchNetworkException(_google, e);
        await sleep(retryDelay(attempt));
        continue;
      }

      final page = await compute(parse, response.body);
      final reason = page.blockReason;
      if (reason == SearchBlockReason.unsupportedClient && !isOver()) {
        debugPrint('Google wants a browser; loading the page in a WebView');
        final browserPage = await browser.load(url, parse);
        if (browserPage != null) {
          _needsBrowser = true;
          return browserPage;
        }
      }
      if (reason != null) {
        debugPrint('Google served a ${reason.name} page');
        throw cooldown.start(reason);
      }

      final status = response.statusCode;
      if (status == 200) return page;
      final canRetry = status == 429 || status >= 500;
      if (!canRetry || attempt >= _maxRetries) throw _errorFor(status);
      await sleep(retryDelay(attempt));
    }
  }

  Future<void> _waitForTurn(bool Function() isOver) async {
    await rateLimiter.acquire();
    if (isOver()) throw const SearchNetworkException(_google);
  }

  SearchException _errorFor(int status) => status == 429
      ? const SearchRateLimitException(_google)
      : SearchHttpException(_google, status);
}
