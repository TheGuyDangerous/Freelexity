import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/parsing/google_links.dart';

void main() {
  test('unwraps redirects and keeps external links', () {
    expect(
      resolveGoogleLink('/url?q=https://dart.dev/&sa=U'),
      'https://dart.dev/',
    );
    expect(
      resolveGoogleLink(
        'https://www.google.com/url?url=https://pub.dev/packages/http&sa=t',
      ),
      'https://pub.dev/packages/http',
    );
    expect(
      resolveGoogleLink('https://support.google.com/websearch'),
      'https://support.google.com/websearch',
    );
  });

  test('drops Google search pages, anchors and odd schemes', () {
    expect(resolveGoogleLink('/search?q=dart'), isNull);
    expect(resolveGoogleLink('https://www.google.co.uk/search?q=dart'), isNull);
    expect(resolveGoogleLink('https://maps.google.com/?q=cafe'), isNull);
    expect(resolveGoogleLink('/url?q=/search%3Fq%3Ddart'), isNull);
    expect(resolveGoogleLink('#'), isNull);
    expect(resolveGoogleLink('javascript:void(0)'), isNull);
    expect(resolveGoogleLink(null), isNull);
  });
}
