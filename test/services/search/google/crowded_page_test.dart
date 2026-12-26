import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  late FakeGoogleBrowser google;

  setUp(() => google = FakeGoogleBrowser());

  Map<String, Object> page(int count, String state) => googlePage(
    state: state,
    results: [
      for (var i = 1; i <= count; i++)
        hiddenRow(i, site: i <= 3 ? ['YouTube'] : null),
    ],
  );

  test('waits for other sites when one fills the first results', () async {
    google.pages.addAll([page(5, 'loading'), page(7, 'loading')]);

    final results = await google.service.search('bees');
    expect(results.map((result) => result.site), [
      'YouTube',
      'YouTube',
      'site4.example',
      'site5.example',
      'site6.example',
    ]);
  });

  test('takes what is there when nothing else comes', () async {
    google.pages.addAll([page(5, 'loading'), page(5, 'interactive')]);
    expect(await google.service.search('bees'), hasLength(5));
  });

  test('takes what is there when the page never ends', () async {
    google.pages.add(page(5, 'loading'));
    expect(await google.service.search('bees'), hasLength(5));
  });
}
