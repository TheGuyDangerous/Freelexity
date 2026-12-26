import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/google_browser.dart';

void main() {
  test('reads the page Android hands back JSON-encoded', () {
    expect(
      WebViewGoogleBrowser.decodeResult('"<html lang=\\"en\\">\\u003Cp>"'),
      '<html lang="en"><p>',
    );
  });

  test('reads the page iOS hands back as it is', () {
    expect(
      WebViewGoogleBrowser.decodeResult('<html><body></body></html>'),
      '<html><body></body></html>',
    );
  });

  test('has no page for empty or odd results', () {
    expect(WebViewGoogleBrowser.decodeResult(''), isNull);
    expect(WebViewGoogleBrowser.decodeResult(42), isNull);
    expect(WebViewGoogleBrowser.decodeResult('"broken'), isNull);
  });

  test('knows when the results are drawn', () {
    expect(WebViewGoogleBrowser.hasResults('<div id="rso">'), isTrue);
    expect(WebViewGoogleBrowser.hasResults('<div id="islrg">'), isTrue);
    expect(WebViewGoogleBrowser.hasResults('<noscript>'), isFalse);
  });

  test('loads nothing without a WebView', () async {
    expect(
      await const WebViewGoogleBrowser().load(
        Uri.parse('https://www.google.com/search?q=flutter'),
        acceptLanguage: 'en-US',
        timeout: const Duration(seconds: 1),
      ),
      isNull,
    );
  });
}
