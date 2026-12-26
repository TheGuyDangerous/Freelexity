import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGoogleBrowser browser;

  setUp(() => browser = FakeGoogleBrowser());

  test('waits past the page that only reloads itself', () async {
    browser.pages.addAll([
      null,
      waitingPage,
      googlePage(address: 'about:blank'),
      googlePage(state: 'loading', results: [hiddenRow(1)]),
      resultsPage(),
    ]);

    expect(await browser.service.search('jaguar'), hasLength(5));
    expect(browser.time.sleeps, hasLength(4));
  });

  test('gives up after 12 seconds', () async {
    final start = browser.time.now;
    browser.pages.add(null);

    await expectLater(
      browser.service.search('jaguar'),
      throwsA(isA<SearchNetworkException>()),
    );
    expect(browser.time.now.difference(start).inSeconds, 12);
    expect(browser.opened, hasLength(1), reason: 'nothing is repeated');
    expect(browser.timesLeft, 1);
  });

  test(
    'a full page it does not know is not called a network problem',
    () async {
      browser.pages.add(googlePage(hasSearchPage: false, links: 12));
      await expectLater(
        browser.service.search('jaguar'),
        throwsA(isA<SearchLayoutException>()),
      );
    },
  );

  test('an unreachable page ends the wait at once', () async {
    browser.hasFailed = true;
    await expectLater(
      browser.service.search('jaguar'),
      throwsA(isA<SearchNetworkException>()),
    );
    expect(browser.time.sleeps, isEmpty);
  });

  test('a web view that cannot start is a network problem', () async {
    browser.failure = StateError('no web view');
    await expectLater(
      browser.service.search('jaguar'),
      throwsA(isA<SearchNetworkException>()),
    );
  });

  test('stops when the user leaves', () async {
    browser.pages.add(waitingPage);
    var looks = 0;
    await expectLater(
      browser.service.search('jaguar', isCancelled: () => ++looks > 5),
      throwsA(isA<SearchCancelledException>()),
    );
    expect(browser.timesLeft, 1);
  });
}
