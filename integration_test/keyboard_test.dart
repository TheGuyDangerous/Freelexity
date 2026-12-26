// Opens the real on-screen keyboard and closes it in every way there is.
// Widget tests cannot do this: their keyboard is only a number.
//
//   flutter test integration_test/keyboard_test.dart -d <iOS simulator>
//
// With --dart-define=PAUSE_SECONDS=3 it waits at every step that prints
// "SHOW", long enough to take a screenshot.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Zero unless PAUSE_SECONDS is set, which the analyzer cannot know.
// ignore: use_named_constants
const _pause = Duration(seconds: int.fromEnvironment('PAUSE_SECONDS'));

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The simulator turns accessibility on shortly after the start. When that
  // happens during the test, the framework takes it for a leak of the test.
  setUpAll(() async {
    for (var i = 0; i < 100 && !binding.semanticsEnabled; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  });

  testWidgets('the keyboard closes in every way and frees the navigation bar', (
    tester,
  ) async {
    final field = find.byType(TextField);
    final hideButton = find.byIcon(Icons.keyboard_hide_outlined);
    final page = find.text('Where knowledge begins');

    double keyboard() =>
        tester.view.viewInsets.bottom / tester.view.devicePixelRatio;
    double screen() =>
        tester.view.physicalSize.height / tester.view.devicePixelRatio;

    /// Pumps until [done]. The suggestions never stop scrolling, so
    /// `pumpAndSettle` would not return.
    Future<void> waitUntil(String what, bool Function() done) async {
      for (var i = 0; i < 100 && !done(); i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(done(), isTrue, reason: what);
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> show(String name) async {
      debugPrint('SHOW $name');
      final end = DateTime.now().add(_pause);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> openKeyboard() async {
      await tester.tap(field);
      await waitUntil('the keyboard opens', () => keyboard() > 150);
      expect(hideButton, findsOneWidget);
      expect(
        tester.getRect(find.byType(NavigationBar)).top,
        greaterThan(screen() - keyboard()),
        reason: 'the keyboard covers the navigation bar',
      );
      expect(tester.getRect(field).bottom, lessThan(screen() - keyboard()));
    }

    Future<void> expectClosed() async {
      await waitUntil('the keyboard closes', () => keyboard() == 0);
      expect(hideButton, findsNothing);
      expect(tester.getRect(find.byType(NavigationBar)).bottom, screen());
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('first_launch', false);
    app.main();
    await waitUntil(
      'the app starts',
      () => find.byType(CustomSearchBar).evaluate().isNotEmpty,
    );
    await show('1-start');

    await openKeyboard();
    await show('2-keyboard-open');
    await tester.drag(field, const Offset(0, 120));
    await expectClosed();
    await show('3-closed-by-swipe-on-field');

    await openKeyboard();
    await tester.drag(page, const Offset(0, 120));
    await expectClosed();
    await show('4-closed-by-swipe-on-page');

    await openKeyboard();
    await tester.tap(page);
    await expectClosed();
    await show('5-closed-by-tap-outside');

    await openKeyboard();
    await tester.enterText(field, 'first line\nsecond line\nthird line');
    await tester.pump(const Duration(milliseconds: 500));
    await show('6-three-lines');
    await tester.tap(hideButton);
    await expectClosed();
    await show('7-closed-by-button');

    await tester.tap(find.text('Library'));
    await waitUntil(
      'the library opens',
      () => find.byType(LibraryScreen).evaluate().isNotEmpty,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(LibraryScreen),
        matching: find.byIcon(Iconsax.search_normal),
      ),
    );
    await waitUntil('the keyboard opens', () => keyboard() > 150);
    await show('8-library-search');
    await tester.tap(hideButton);
    await expectClosed();
    await show('9-library-closed');
  });
}
