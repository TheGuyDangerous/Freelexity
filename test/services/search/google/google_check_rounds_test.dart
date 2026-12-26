import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('pages the user opens himself are not another check', () async {
    const consent = 'https://consent.google.com/ml?continue=x';
    const terms = 'https://policies.google.com/terms';
    final browser = FakeGoogleBrowser();
    browser.pages.addAll([
      checkPage(isNew: true),
      googlePage(address: terms, isNew: true, hasSearchPage: false),
      checkPage(isNew: true),
      googlePage(address: consent, isNew: true, hasSearchPage: false),
      googlePage(address: '$consent&hl=es', isNew: true, hasSearchPage: false),
      resultsPage(),
    ]);
    var looks = 0;
    browser.service.checks.show = (check) async {
      while (!check.isSolved) {
        await check.look();
        looks++;
        expect(check.isRepeated, isFalse, reason: '${check.address}');
      }
    };

    expect(await browser.service.search('jaguar'), hasLength(5));
    expect(looks, 5);
  });
}
