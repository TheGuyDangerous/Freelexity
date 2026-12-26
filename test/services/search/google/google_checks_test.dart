import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:freelexity/widgets/web_check/web_check.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeGoogleBrowser browser;
  late List<WebCheck> shown;

  setUp(() {
    browser = FakeGoogleBrowser();
    shown = [];
  });

  void answerChecks(Future<void> Function(WebCheck check) answer) {
    browser.service.checks.show = (check) {
      shown.add(check);
      return answer(check);
    };
  }

  test('goes on with the same question, however long it took', () async {
    browser.pages.addAll([checkPage(isNew: true), resultsPage()]);
    answerChecks((check) async {
      expect(check.address.path, '/sorry/index');
      browser.time.advance(const Duration(minutes: 4));
      await check.look();
    });

    expect(await browser.service.search('jaguar'), hasLength(5));
    expect(shown.single.isSolved, isTrue);
    expect(shown.single.original, browser.opened.single);
    expect(browser.opened, hasLength(1), reason: 'the search is not repeated');
  });

  test('counts each new check and stops after three', () async {
    browser.pages.addAll([
      for (var i = 0; i < 4; i++) ...[checkPage(isNew: true), checkPage()],
      resultsPage(),
    ]);
    answerChecks((check) async {
      expect(check.isRepeated, isFalse);
      for (var i = 0; i < 5; i++) {
        await check.look();
      }
      expect(check.isRepeated, isTrue);
      expect(check.isStopped, isFalse);
      await check.look();
      expect(check.isStopped, isTrue);
    });

    await expectLater(
      browser.service.search('jaguar'),
      throwsA(isA<SearchCheckLeftException>()),
    );
    expect(shown, hasLength(1), reason: 'the sheet stays open');
  });

  test('leaving the check ends the waiting searches too', () async {
    browser.pages.add(checkPage());
    answerChecks((_) async {});

    final searches = [
      browser.service.search('one'),
      browser.service.search('two'),
      browser.service.searchImages('three'),
    ];
    for (final search in searches) {
      await expectLater(search, throwsA(isA<SearchCheckLeftException>()));
    }
    expect(shown, hasLength(1));
    expect(browser.opened, hasLength(1));
  });

  test('without a screen to show it on, says so', () async {
    browser.pages.add(checkPage());
    await expectLater(
      browser.service.search('jaguar'),
      throwsA(isA<SearchCheckNeededException>()),
    );
  });
}
