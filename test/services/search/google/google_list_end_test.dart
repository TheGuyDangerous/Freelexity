@Timeout(Duration(minutes: 3))
library;

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/google/chrome.dart';

void main() {
  final skip = chrome == null ? 'needs Chrome, which CI has' : false;

  test('knows when the list of results has ended', () async {
    final page = await readInChrome('web_results', 'results');
    expect(page['isListComplete'], isTrue);
  }, skip: skip);

  test('does not take a page cut off in the list for a whole one', () async {
    final page = await readInChrome('video_results', 'results');
    expect(page['results'], isNotEmpty);
    expect(page['isListComplete'], isFalse);
  }, skip: skip);
}
