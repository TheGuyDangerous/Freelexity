import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/google/fake_google.dart';
import '../../../helpers/google/google_fixture.dart';

void main() {
  late FakeGoogle fake;

  setUp(() => fake = FakeGoogle());

  test('loads a page that wants JavaScript in the browser', () async {
    final browser = FakeBrowser(fixture('web_results.html'));
    final google = fake.service(
      (_) async => html(fixture('enable_javascript.html')),
      browser: browser,
    );

    final results = await google.search('flutter framework', maxResults: 2);

    expect(results.map((r) => r.title), [
      'Flutter - Build apps for any screen',
      'Flutter documentation',
    ]);
    expect(fake.requests, hasLength(1));
    expect(browser.urls.single.queryParameters['q'], 'flutter framework');
    expect(browser.acceptLanguages.single, 'en-US,en;q=0.9');
  });

  test('also for "browser not supported" pages and image search', () async {
    final browser = FakeBrowser(fixture('image_results.html'));
    final google = fake.service(
      (_) async => html(fixture('unsupported_browser.html')),
      browser: browser,
    );

    final images = await google.searchImages('flutter logo');

    expect(images, isNotEmpty);
    expect(browser.urls.single.queryParameters['udm'], '2');
  });

  test('goes to the browser first once Google wanted it', () async {
    final browser = FakeBrowser(fixture('web_results.html'));
    final google = fake.service(
      (_) async => html(fixture('enable_javascript.html')),
      browser: browser,
    );

    await google.search('flutter', maxResults: 1);
    await google.search('dart', maxResults: 1);

    expect(fake.requests, hasLength(1), reason: 'no second refused request');
    expect(browser.urls.map((u) => u.queryParameters['q']), [
      'flutter',
      'dart',
    ]);
  });
}
