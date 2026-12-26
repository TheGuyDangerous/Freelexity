import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';

void main() {
  group('SearchProviderType', () {
    test('parses stored names and rejects unknown ones', () {
      expect(SearchProviderType.tryParse('brave'), SearchProviderType.brave);
      expect(SearchProviderType.tryParse('google'), SearchProviderType.google);
      expect(SearchProviderType.tryParse('bing'), isNull);
      expect(SearchProviderType.tryParse(null), isNull);
    });

    test('only Brave needs an API key', () {
      expect(SearchProviderType.brave.requiresApiKey, isTrue);
      expect(SearchProviderType.google.requiresApiKey, isFalse);
    });
  });

  group('SearchResult', () {
    test('turns into the same map keys for every provider', () {
      const brave = SearchResult(
        title: 'Flutter',
        url: 'https://flutter.dev/',
        description: 'Build apps',
        provider: SearchProviderType.brave,
      );
      const google = SearchResult(
        title: 'Flutter',
        url: 'https://www.flutter.dev/docs',
        description: 'Build apps',
        date: 'Mar 4, 2024',
        provider: SearchProviderType.google,
      );

      expect(brave.toMap().keys, unorderedEquals(google.toMap().keys));
      expect(google.toMap(), {
        'title': 'Flutter',
        'url': 'https://www.flutter.dev/docs',
        'description': 'Build apps',
        'date': 'Mar 4, 2024',
        'favicon':
            'https://www.google.com/s2/favicons?domain=flutter.dev&sz=64',
        'provider': 'google',
      });
      expect(brave.toMap()['date'], isNull);
      expect(brave.toMap()['provider'], 'brave');
    });

    test('domain drops www and survives a broken URL', () {
      const result = SearchResult(
        title: 't',
        url: 'https://www.dart.dev/guides',
        provider: SearchProviderType.google,
      );
      expect(result.domain, 'dart.dev');
      expect(hostWithoutWww('not a url'), '');
    });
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
