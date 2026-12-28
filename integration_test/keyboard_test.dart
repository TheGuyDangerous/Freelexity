import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/screens/home/home_screen.dart';
import 'package:freelexity/screens/home/home_screen_state.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/widgets/home/home_tabs.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/pictures.dart';
import 'helpers/real_keyboard.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (var i = 0; i < 100 && !binding.semanticsEnabled; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  });

  testWidgets('the keyboard closes in every way and frees the navigation bar', (
    tester,
  ) async {
    final keyboard = RealKeyboard(tester);
    final page = find.text('Where knowledge begins');

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('first_launch', false);
    app.main();
    await waitUntil(
      tester,
      'the app starts',
      () => find.byType(CustomSearchBar).evaluate().isNotEmpty,
    );
    await showStep(tester, '1-start');

    await keyboard.open();
    await showStep(tester, '2-keyboard-open');
    await tester.drag(keyboard.field, const Offset(0, 120));
    await keyboard.expectClosed();
    await showStep(tester, '3-closed-by-swipe-on-field');

    await keyboard.open();
    await tester.drag(page, const Offset(0, 120));
    await keyboard.expectClosed();
    await showStep(tester, '4-closed-by-swipe-on-page');

    await keyboard.open();
    await tester.tap(page);
    await keyboard.expectClosed();
    await showStep(tester, '5-closed-by-tap-outside');

    await keyboard.open();
    await tester.enterText(
      keyboard.field,
      'first line\nsecond line\nthird line',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await showStep(tester, '6-three-lines');
    await tester.tap(keyboard.hideButton);
    await keyboard.expectClosed();
    await showStep(tester, '7-closed-by-button');

    tester
        .state<HomeScreenState>(find.byType(HomeScreen))
        .setCurrentIndex(HomeTabs.library);
    await waitUntil(
      tester,
      'the library opens',
      () => find.byType(LibraryScreen).evaluate().isNotEmpty,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(LibraryScreen),
        matching: find.byIcon(Iconsax.search_normal),
      ),
    );
    await keyboard.waitUntilOpen();
    await showStep(tester, '8-library-search');
    await tester.tap(keyboard.hideButton);
    await keyboard.expectClosed();
    await showStep(tester, '9-library-closed');
  });
}
