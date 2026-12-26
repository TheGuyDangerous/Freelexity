import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/google_links.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGoogleBrowser browser;

  setUp(() => browser = FakeGoogleBrowser());

  test('opens the start page once and searches without waiting', () async {
    browser.pages.add(resultsPage());

    await browser.service.warmUp();
    await browser.service.warmUp();
    await browser.service.search('jaguar');

    expect(browser.opened, [googleStartPage, googleSearchUrl('jaguar')]);
    expect(browser.time.sleeps, isEmpty);
  });

  test('warms nothing up once a question was asked', () async {
    browser.pages.add(resultsPage());

    await browser.service.search('jaguar');
    await browser.service.warmUp();

    expect(browser.opened, hasLength(1));
  });

  test('starting without a connection is not an error', () async {
    browser.failure = StateError('offline');
    await browser.service.warmUp();
  });

  test('a start page that stays is a slow network', () async {
    browser.pages.add(
      googlePage(address: '$googleStartPage/', hasSearchPage: false, links: 12),
    );
    await browser.service.warmUp();
    await expectLater(
      browser.service.search('jaguar'),
      throwsA(isA<SearchNetworkException>()),
    );
  });

  test('pictures do not push back the next question', () async {
    browser.pages.add(resultsPage());
    await browser.service.search('one');
    browser.time.advance(const Duration(seconds: 5));

    await browser.service.searchImages('one').catchError((_) => <Never>[]);
    await browser.service.search('two');

    expect(browser.time.sleeps, isEmpty);
  });

  test('a question ends the search for pictures', () async {
    browser.pages.add(waitingPage);
    final pictures = expectLater(
      browser.service.searchImages('one'),
      throwsA(isA<SearchCancelledException>()),
    );
    await Future<void>.value();
    browser.pages.setAll(0, [resultsPage()]);

    expect(await browser.service.search('two'), hasLength(5));
    await pictures;
  });
}
