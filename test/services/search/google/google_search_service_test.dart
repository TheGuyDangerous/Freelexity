import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGoogleBrowser browser;

  setUp(() => browser = FakeGoogleBrowser());

  test('asks Google once, in the app language', () async {
    useLocale('hi');
    browser.pages.add(resultsPage());

    final results = await browser.service.search('jaguar speed');

    expect(browser.opened.single.toString(), startsWith('https://www.google'));
    expect(browser.opened.single.path, '/search');
    expect(browser.opened.single.queryParameters, {
      'q': 'jaguar speed',
      'hl': 'hi',
    });
    expect(results.map((r) => r.title), hasLength(5));
    expect(browser.timesLeft, 1, reason: 'the page is closed afterwards');
  });

  test('keeps the hidden link and shows the site behind it', () async {
    browser.pages.add(
      googlePage(
        results: [
          hiddenRow(1),
          hiddenRow(2, site: ['YouTube · DD News', '3K views']),
          hiddenRow(3, site: []),
          shownRow,
        ],
      ),
    );

    final results = await browser.service.search('jaguar');

    expect(results.map((r) => r.site), [
      'site1.example',
      'YouTube',
      '',
      'flutter.dev',
    ]);
    expect(results.map((r) => r.isLinkHidden), [true, true, true, false]);
    expect(results.first.url, 'https://www.google.com/goto?url=1');
    expect(results.last.description, 'Build apps.');
  });

  test('finds pictures with their page', () async {
    browser.pages.add(
      googlePage(
        results: [
          {'url': 'https://img.example/a.jpg', 'page': 'https://www.cats.org/'},
        ],
      ),
    );

    final images = await browser.service.searchImages('jaguar');

    expect(browser.opened.single.queryParameters['udm'], '2');
    expect(images.single.url, 'https://img.example/a.jpg');
    expect(images.single.websiteName, 'cats.org');
  });

  test('says the layout changed when a full page has no results', () async {
    browser.pages.add(googlePage(links: 12));
    await expectLater(
      browser.service.search('jaguar'),
      throwsA(isA<SearchLayoutException>()),
    );
  });

  test('finds nothing on a page that has no links either', () async {
    browser.pages.add(googlePage());
    expect(await browser.service.search('qzxv'), isEmpty);
  });
}
