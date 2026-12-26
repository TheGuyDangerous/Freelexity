import 'package:flutter_test/flutter_test.dart';

import '../helpers/failures.dart';
import '../helpers/fake_google.dart';
import '../helpers/google_fixture.dart';

import 'package:freelexity/services/search_exceptions.dart';

void main() {
  late FakeGoogle fake;

  setUp(() => fake = FakeGoogle());

  test('says Google wants a browser when the browser fails', () async {
    final google = fake.service(
      (_) async => html(fixture('enable_javascript.html')),
      browser: FakeBrowser(null),
    );

    await expectLater(
      google.search('flutter'),
      blockedBy(SearchBlockReason.unsupportedClient),
    );
  });

  test('reports a CAPTCHA the browser gets', () async {
    final google = fake.service(
      (_) async => html(fixture('enable_javascript.html')),
      browser: FakeBrowser(fixture('captcha.html')),
    );

    await expectLater(
      google.search('flutter'),
      blockedBy(SearchBlockReason.captcha),
    );
  });

  test('is not asked for pages Google answered over HTTP', () async {
    final browser = FakeBrowser(fixture('web_results.html'));
    final google = fake.service(
      (_) async => html(fixture('consent.html')),
      browser: browser,
    );

    await expectLater(
      google.search('flutter'),
      throwsA(isA<SearchBlockedException>()),
    );
    expect(
      browser.urls,
      isEmpty,
      reason: 'a consent page is no JavaScript problem',
    );
  });
}
