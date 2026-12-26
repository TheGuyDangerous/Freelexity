import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/web_view_google_browser.dart';

void main() {
  test('reads the reply of either platform', () {
    const decode = WebViewGoogleBrowser.decodeReply;
    expect(decode('{"state":"complete"}'), '{"state":"complete"}');
    expect(decode(r'"{\"state\":\"complete\"}"'), '{"state":"complete"}');
    expect(decode(1), isNull);
  });
}
