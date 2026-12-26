import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGoogleBrowser browser;

  setUp(() => browser = FakeGoogleBrowser());

  for (final (name, page) in [
    ('the page that only reloads itself', waitingPage),
    ('a half loaded page', googlePage(state: 'loading', links: 12)),
  ]) {
    test('$name is a network problem', () async {
      browser.pages.add(page);
      await expectLater(
        browser.service.search('jaguar'),
        throwsA(isA<SearchNetworkException>()),
      );
    });
  }

  test('gives the results it has when the time is over', () async {
    browser.pages.add(googlePage(state: 'loading', results: [hiddenRow(1)]));
    expect(await browser.service.search('jaguar'), hasLength(1));
  });

  test('waits for the text under the last result', () async {
    final rows = [for (var i = 1; i <= 5; i++) hiddenRow(i)];
    final cutOff = {...rows.last, 'snippet': ''};
    browser.pages.addAll([
      googlePage(state: 'loading', results: [...rows.take(4), cutOff]),
      googlePage(state: 'loading', results: [...rows, hiddenRow(6)]),
    ]);

    final results = await browser.service.search('jaguar');
    expect(results, hasLength(5));
    expect(results.last.description, 'Snippet 5');
  });
}
