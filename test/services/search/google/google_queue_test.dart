import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGoogleBrowser browser;

  setUp(() => browser = FakeGoogleBrowser());

  test('searches one after the other, two seconds apart', () async {
    browser.pages.addAll([waitingPage, resultsPage(1), resultsPage(2)]);

    final both = await Future.wait([
      browser.service.search('one'),
      browser.service.search('two'),
    ]);

    expect(both.map((results) => results.length), [1, 2]);
    expect(browser.opened.map((url) => url.queryParameters['q']), [
      'one',
      'two',
    ]);
    expect(browser.time.sleeps.last, const Duration(milliseconds: 1950));
  });

  test('opens the next page only once the last one is closed', () async {
    browser.pages.add(resultsPage());
    final closed = browser.closing = Completer<void>();
    await browser.service.search('one');
    browser.time.advance(const Duration(seconds: 5));

    final second = browser.service.search('two');
    await pumpEventQueue();
    expect(browser.opened, hasLength(1));

    closed.complete();
    expect(await second, hasLength(5));
  });

  test('a failed search does not stop the next one', () async {
    browser.hasFailed = true;
    final first = browser.service.search('one');
    final second = browser.service.search('two');

    await expectLater(first, throwsA(isA<SearchNetworkException>()));
    browser
      ..hasFailed = false
      ..pages.add(resultsPage());
    expect(await second, hasLength(5));
  });

  test('a waiting search the user left is never sent', () async {
    browser.pages.add(resultsPage());
    var isLeft = false;
    final first = browser.service.search('one');
    final second = browser.service.search('two', isCancelled: () => isLeft);
    final left = expectLater(second, throwsA(isA<SearchCancelledException>()));
    isLeft = true;

    await first;
    await left;
    expect(browser.opened, hasLength(1));
  });
}
