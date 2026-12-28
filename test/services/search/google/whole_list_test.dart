import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  late FakeGoogleBrowser google;

  setUp(() => google = FakeGoogleBrowser());

  Map<String, Object> loading(int count, {required bool isListComplete}) => {
    ...resultsPage(count),
    'state': 'loading',
    'isListComplete': isListComplete,
  };

  test('takes the whole list before the page is loaded', () async {
    google.pages.addAll([
      loading(3, isListComplete: false),
      loading(4, isListComplete: true),
    ]);

    final start = google.time.now;
    const looks = Duration(seconds: 1);
    final results = await google.service.search('bees', maxResults: 10);

    expect(results, hasLength(4));
    expect(google.time.now.difference(start), lessThan(looks));
  });

  test('an empty list may still be filled', () async {
    google.pages.addAll([loading(0, isListComplete: true), resultsPage(2)]);

    expect(await google.service.search('bees'), hasLength(2));
  });
}
