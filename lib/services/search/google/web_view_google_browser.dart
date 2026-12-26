import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'google_browser.dart';
import 'google_links.dart';

class WebViewGoogleBrowser implements GoogleBrowser {
  static const Duration _scriptTimeout = Duration(seconds: 3);
  static const Set<int> _harmlessErrors = {-999, 102};

  late final WebViewController controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: _decide,
        onWebResourceError: _noteError,
      ),
    );
  bool _hasFailed = false;

  @override
  bool get hasFailed => _hasFailed;

  @override
  Widget get view => WebViewWidget(
    controller: controller,
    gestureRecognizers: const {Factory(EagerGestureRecognizer.new)},
  );

  NavigationDecision _decide(NavigationRequest request) {
    final address = Uri.tryParse(request.url);
    final isAllowed =
        !request.isMainFrame ||
        request.url == 'about:blank' ||
        (address != null && isGoogleAddress(address));
    return isAllowed ? NavigationDecision.navigate : NavigationDecision.prevent;
  }

  void _noteError(WebResourceError error) {
    if (error.isForMainFrame != true) return;
    if (!_harmlessErrors.contains(error.errorCode)) _hasFailed = true;
  }

  @override
  Future<void> open(Uri address) {
    _hasFailed = false;
    return controller.loadRequest(address);
  }

  @override
  Future<String?> run(String scriptName) async {
    try {
      final script = await rootBundle.loadString(
        'assets/google/$scriptName.js',
      );
      final reply = await controller
          .runJavaScriptReturningResult(script)
          .timeout(_scriptTimeout);
      return decodeReply(reply);
    } on Exception {
      return null;
    }
  }

  @visibleForTesting
  static String? decodeReply(Object reply) {
    if (reply is! String) return null;
    return reply.startsWith('"') ? jsonDecode(reply) as String : reply;
  }

  @override
  Future<void> goBack() => controller.goBack();

  @override
  Future<void> leave() async {
    await run('leave');
    await controller.loadRequest(Uri.parse('about:blank'));
  }

  @override
  Future<void> reset() async {
    await WebViewCookieManager().clearCookies();
    await controller.clearLocalStorage();
    await controller.clearCache();
  }
}
