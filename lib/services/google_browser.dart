import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';

abstract interface class GoogleBrowser {
  Future<String?> load(
    Uri url, {
    required String acceptLanguage,
    required Duration timeout,
  });
}

class WebViewGoogleBrowser implements GoogleBrowser {
  const WebViewGoogleBrowser();

  static const Duration _settle = Duration(milliseconds: 400);
  static const int _reads = 6;

  static const String _readPage = 'document.documentElement.outerHTML';

  @override
  Future<String?> load(
    Uri url, {
    required String acceptLanguage,
    required Duration timeout,
  }) async {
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
    unawaited(controller.loadRequest(Uri.parse('about:blank')));
    return html;
  }

  @visibleForTesting
  static bool hasResults(String html) =>
      html.contains('id="rso"') || html.contains('id="islrg"');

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
