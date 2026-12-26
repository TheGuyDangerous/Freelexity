import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home/home_screen_page.dart';

void main() {
  testWidgets('a launch from the search bar widget focuses the search field', (
    tester,
  ) async {
    final page = HomeScreenPage(
      tester,
      launchedWith: 'freelexity://search?focus=1',
    );
    await page.open();

    expect(page.searchFocus.hasFocus, isTrue);
    await page.close();
  });

  testWidgets('a normal launch leaves the search field alone', (tester) async {
    final page = HomeScreenPage(tester);
    await page.open();

    expect(page.searchFocus.hasFocus, isFalse);
    expect(page.speechCalls, isNot(contains('listen')));
    await page.close();
  });

  testWidgets('a launch from the voice button starts listening', (
    tester,
  ) async {
    final page = HomeScreenPage(tester, launchedWith: 'freelexity://voice');
    await page.open();

    expect(page.speechCalls, contains('listen'));
    await page.close();
  });

  testWidgets(
    'a widget tap on another tab goes back to search and focuses it',
    (tester) async {
      final page = HomeScreenPage(tester);
      await page.open();
      await tester.tap(find.text('Library'));
      await page.pumpFrames();
      expect(find.byType(TextField), findsNothing);

      await page.tapWidget('freelexity://search?focus=1');

      expect(page.searchFocus.hasFocus, isTrue);
      await page.close();
    },
  );
}
