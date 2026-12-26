import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/parsing/google_search_parser.dart';

import '../../../../helpers/google/google_fixture.dart';

import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  test('parseGoogleWebPage returns results and the next link together', () {
    final page = parseGoogleWebPage(fixture('web_results.html'), maxResults: 3);
    expect(page.blockReason, isNull);
    expect(page.hasNextPage, isTrue);
    expect(page.results.map((r) => r.url), [
      'https://flutter.dev/',
      'https://docs.flutter.dev/',
      'https://en.wikipedia.org/wiki/Flutter_(software)',
    ]);
  });

  test('parseGoogleWebPage reports a block instead of results', () {
    final page = parseGoogleWebPage(fixture('captcha.html'));
    expect(page.blockReason, SearchBlockReason.captcha);
    expect(page.results, isEmpty);
    expect(page.hasNextPage, isFalse);
  });

  test('parseGoogleImagePage returns images or the block reason', () {
    final images = parseGoogleImagePage(fixture('image_results_basic.html'));
    expect(images.blockReason, isNull);
    expect(images.results, hasLength(3));

    final blocked = parseGoogleImagePage(fixture('consent.html'));
    expect(blocked.blockReason, SearchBlockReason.consent);
    expect(blocked.results, isEmpty);
  });
}
