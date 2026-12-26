import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';

void main() {
  test('a result turns into a map the thread screens read', () {
    const result = SearchResult(
      title: 'Flutter',
      url: 'https://www.google.com/goto?url=x',
      site: 'flutter.dev',
      description: 'Build apps',
      isLinkHidden: true,
      provider: SearchProviderType.google,
    );

    expect(result.toMap(), {
      'title': 'Flutter',
      'url': 'https://www.google.com/goto?url=x',
      'site': 'flutter.dev',
      'description': 'Build apps',
      'isLinkHidden': true,
      'provider': 'google',
    });
  });

  test('the site comes from the link in threads saved before', () {
    expect(siteOf({'url': 'https://www.dart.dev/guides'}), 'dart.dev');
    expect(siteOf({'url': 'https://x.com', 'site': 'YouTube'}), 'YouTube');
    expect(siteOf({}), '');
    expect(hostWithoutWww('not a url'), '');
  });

  test('ImageResult keeps the url, websiteName and favicon keys', () {
    const image = ImageResult(
      url: 'https://example.com/a.png',
      websiteName: 'example.com',
      favicon: 'https://example.com/favicon.ico',
    );
    expect(image.toMap(), {
      'url': 'https://example.com/a.png',
      'websiteName': 'example.com',
      'favicon': 'https://example.com/favicon.ico',
    });
  });
}
