@Timeout(Duration(minutes: 3))
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/google_page.dart';

import '../../../helpers/google/chrome.dart';

void main() {
  final skip = chrome == null ? 'needs Chrome, which CI has' : false;

  Future<List<List<Object?>>> rows(String page, String script) async {
    final reply = await readInChrome(page, script);
    return [
      for (final row in reply['results'] as List)
        (row as Map<String, dynamic>).values.toList(),
    ];
  }

  test('reads a real page whose links are hidden', () async {
    final results = await rows('real_results_english', 'results');

    expect(results, hasLength(5));
    for (final [title, url, hidden, _, snippet, ...] in results) {
      expect(title, isNotEmpty);
      expect(url, startsWith('https://www.google.com/goto?url=hidden-'));
      expect(hidden, isTrue);
      expect((snippet! as String).length, greaterThan(40));
    }
    expect(results.first[3], ['Stack Overflow', '7 answers · 14 years ago']);
    expect(results[1][3], ['GeeksforGeeks', 'https://www.geeksforgeeks.org']);
  }, skip: skip);

  test('reads a real Hindi page', () async {
    final results = await rows('real_results_hindi', 'results');
    expect(results.first.first, 'भारत का संविधान');
    expect(results, hasLength(3));
  }, skip: skip);

  test('reads real addresses and leaves out the ads', () async {
    final results = await rows('web_results', 'results');

    expect(results, hasLength(7));
    expect(results.first[1], 'https://flutter.dev/');
    expect(results.map((row) => row[2]), everyElement(isFalse));
    expect(
      results.map((row) => row.first),
      isNot(contains(contains('Enroll Today'))),
    );
  }, skip: skip);

  test('finds what people also ask', () async {
    final page = await readInChrome('web_results', 'results');
    expect(page['questions'], ['Is Flutter a framework or language?']);

    final without = await readInChrome('no_results', 'results');
    expect(without['questions'], isEmpty);
  }, skip: skip);

  test('finds the icon, the picture and the play mark of a video', () async {
    final results = await rows('video_results', 'results');

    expect(results.first.skip(5), [
      startsWith('data:image/png;base64,'),
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:video',
      isTrue,
    ]);
    expect(results.last.skip(5), [isNull, isNull, isFalse]);
  }, skip: skip);

  test('finds the full pictures of a real page', () async {
    final results = await rows('real_images', 'images');

    expect(results, hasLength(3));
    expect(results[1], [
      startsWith('https://res.cloudinary.com/roundglass/image/upload/v16'),
      startsWith('https://encrypted-tbn0.gstatic.com/images?q=tbn:'),
      'https://roundglasssustain.com/photo-stories/kingfishers-india',
    ]);
  }, skip: skip);

  test('tells a page without results from one it cannot read', () async {
    final reply = await readInChrome('no_results', 'results');
    expect(reply['results'], isEmpty);
    expect(reply['hasSearchPage'], isTrue);
    expect(reply['links'], lessThan(GooglePage.linksOfARealPage));

    final unknown = await readInChrome('unknown_layout', 'results');
    expect(unknown['results'], isEmpty);
    expect(unknown['links'], GooglePage.linksOfARealPage);
  }, skip: skip);
}
