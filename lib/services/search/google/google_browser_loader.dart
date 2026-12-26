import 'package:flutter/foundation.dart';

import '../../../utils/search_language.dart';
import '../search_exceptions.dart';
import 'google_browser.dart';
import 'google_cooldown.dart';
import 'google_pages.dart';

class GoogleBrowserLoader {
  static const Duration _timeout = Duration(seconds: 10);

  final GoogleBrowser browser;
  final GoogleCooldown cooldown;

  const GoogleBrowserLoader({required this.browser, required this.cooldown});

  Future<P?> load<P extends GooglePage>(
    Uri url,
    P Function(String html) parse,
  ) async {
    final html = await browser.load(
      url,
      acceptLanguage: SearchLanguage.acceptLanguage(),
      timeout: _timeout,
    );
    if (html == null) return null;

    final page = await compute(parse, html);
    final reason = page.blockReason;
    if (reason == null) return page;
    if (reason == SearchBlockReason.unsupportedClient) return null;
    debugPrint('Google served the browser a ${reason.name} page');
    throw cooldown.start(reason);
  }
}
