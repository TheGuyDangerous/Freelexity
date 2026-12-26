import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Loads a Google page in a real browser engine.
///
/// Google answers plain HTTP clients more and more often with a page that
/// asks to turn on JavaScript or says the browser is not supported, and no
/// results. A browser engine runs that JavaScript and gets the results.
abstract interface class GoogleBrowser {
  /// The HTML of [url] once it has loaded and drawn its results, or null
  /// when it could not be loaded within [timeout].
  Future<String?> load(
    Uri url, {
    required String acceptLanguage,
    required Duration timeout,
  });
}

/// A [GoogleBrowser] on the system WebView (Android) or WKWebView (iOS),
/// without showing it.
class WebViewGoogleBrowser implements GoogleBrowser {
  const WebViewGoogleBrowser();

  /// Google draws the results with script after the page has loaded, so the
  /// page is read again a few times until they are there.
  static const Duration _settle = Duration(milliseconds: 400);
  static const int _reads = 6;

  static const String _readPage = 'document.documentElement.outerHTML';

  @override
  Future<String?> load(
    Uri url, {
    required String acceptLanguage,
    required Duration timeout,
  }) async {
    // No WebView in unit tests or on desktop.
    if (WebViewPlatform.instance == null) return null;
    try {
      return await _load(url, acceptLanguage).timeout(timeout);
    } on TimeoutException {
      debugPrint('The browser did not load Google in $timeout');
      return null;
    } catch (e) {
      debugPrint('The browser could not load Google: $e');
      return null;
    }
  }

  Future<String?> _load(Uri url, String acceptLanguage) async {
    final loaded = Completer<void>();
    final controller = WebViewController();
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (_) {
          if (!loaded.isCompleted) loaded.complete();
        },
        onWebResourceError: (error) {
          if ((error.isForMainFrame ?? true) && !loaded.isCompleted) {
            loaded.completeError(StateError(error.description));
          }
        },
      ),
    );
    await controller.loadRequest(
      url,
      headers: {'Accept-Language': acceptLanguage},
    );
    await loaded.future;

    String? html;
    for (var read = 0; read < _reads; read++) {
      html = decodeResult(
        await controller.runJavaScriptReturningResult(_readPage),
      );
      if (html != null && hasResults(html)) break;
      await Future<void>.delayed(_settle);
    }
    // Let the engine drop the page and its scripts.
    unawaited(controller.loadRequest(Uri.parse('about:blank')));
    return html;
  }

  /// Whether [html] already holds Google's result list.
  @visibleForTesting
  static bool hasResults(String html) =>
      html.contains('id="rso"') || html.contains('id="islrg"');

  /// The page's HTML from what the engine returned: Android hands strings
  /// back JSON-encoded, iOS as they are.
  @visibleForTesting
  static String? decodeResult(Object result) {
    if (result is! String || result.isEmpty) return null;
    if (result.startsWith('"')) {
      try {
        final decoded = jsonDecode(result);
        return decoded is String ? decoded : null;
      } on FormatException {
        return null;
      }
    }
    return result;
  }
}
