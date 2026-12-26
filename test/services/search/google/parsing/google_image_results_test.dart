import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/google/google_fixture.dart';
import '../../../../helpers/google/google_parsing.dart';

void main() {
  test('reads thumbnails and source sites from image tiles', () {
    final images = parseGoogleImageResults(fixture('image_results.html'));

    expect(images.map((i) => i.toMap()), [
      {
        'url':
            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcFixture1&s',
        'websiteName': 'docs.flutter.dev',
        'favicon':
            'https://www.google.com/s2/favicons?domain=docs.flutter.dev&sz=64',
      },
      {
        'url':
            'https://encrypted-tbn1.gstatic.com/images?q=tbn:ANd9GcFixture2&s',
        'websiteName': 'wikipedia.org',
        'favicon':
            'https://www.google.com/s2/favicons?domain=wikipedia.org&sz=64',
      },
      {
        'url':
            'https://encrypted-tbn3.gstatic.com/images?q=tbn:ANd9GcFixture5&s',
        'websiteName': 'pub.dev',
        'favicon': 'https://www.google.com/s2/favicons?domain=pub.dev&sz=64',
      },
    ]);
  });

  test('reads basic HTML tiles, /url?q= sources and imgres links', () {
    final images = parseGoogleImageResults(fixture('image_results_basic.html'));

    expect(images.map((i) => i.url), [
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcBasic1&s',
      'https://encrypted-tbn1.gstatic.com/images?q=tbn:ANd9GcBasic2&s',
      'https://photos.example.org/bridge-fog.jpg',
    ]);
    expect(images.map((i) => i.websiteName), [
      'en.wikipedia.org',
      'nps.gov',
      'photos.example.org',
    ]);
  });

  test('falls back to full-size URLs in script data', () {
    final images = parseGoogleImageResults(
      fixture('image_results_script_only.html'),
    );

    expect(images.map((i) => i.url), [
      'https://cdn.example.net/photos/aurora-lake.jpg?w=1600',
      'https://images.example.org/green-aurora.webp',
    ]);
    expect(images.map((i) => i.websiteName), [
      'cdn.example.net',
      'images.example.org',
    ]);
  });

  test('honours maxResults and skips Google logos and icons', () {
    final images = parseGoogleImageResults(
      fixture('image_results.html'),
      maxResults: 1,
    );
    expect(images, hasLength(1));

    final all = parseGoogleImageResults(fixture('image_results.html'));
    for (final image in all) {
      expect(image.url, isNot(contains('favicon')));
      expect(image.url, isNot(contains('branding')));
      expect(image.url, isNot(startsWith('data:')));
    }
  });

  test('returns nothing for interstitial pages', () {
    expect(parseGoogleImageResults(fixture('enable_javascript.html')), isEmpty);
    expect(parseGoogleImageResults(fixture('consent.html')), isEmpty);
  });
}
