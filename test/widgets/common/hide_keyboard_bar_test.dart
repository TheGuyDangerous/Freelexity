import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/keyboard_dismisser.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home/keyboard_page.dart';

void main() {
  group('the hide keyboard button', () {
    testWidgets('is named in the app language', (tester) async {
      final app = KeyboardPage(tester);
      await app.open(locale: const Locale('fr'));
      await app.openKeyboard();
      app.setKeyboardHeight(300);
      await tester.pump();

      expect(find.bySemanticsLabel('Masquer le clavier'), findsOneWidget);
      expect(app.hideButton, findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('sits above the keyboard and closes it', (tester) async {
      final app = KeyboardPage(tester);
      await app.open();
      await app.openKeyboard();
      expect(app.hideButton, findsNothing);

      app.setKeyboardHeight(300);
      await tester.pump();

      expect(tester.getBottomLeft(app.hideButton).dy, 600 - 300);
      expect(
        tester.getBottomLeft(find.byKey(KeyboardPage.emptyArea)).dy,
        600 - 300 - KeyboardDismisser.barHeight,
      );

      await tester.tap(app.hideButton);
      await tester.pump();
      expect(app.focused, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);

      app.setKeyboardHeight(0);
      await tester.pump();
      expect(app.hideButton, findsNothing);
      expect(tester.getBottomLeft(find.byKey(KeyboardPage.emptyArea)).dy, 600);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('works with a screen reader', (tester) async {
      final app = KeyboardPage(tester);
      await app.open();
      await app.openKeyboard();
      app.setKeyboardHeight(300);
      await tester.pump();

      tester.semantics.tap(find.semantics.byLabel('Hide keyboard'));
      await tester.pump();

      expect(app.focused, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('is not there for a hardware keyboard shortcut bar', (
      tester,
    ) async {
      final app = KeyboardPage(tester);
      await app.open();
      app.setKeyboardHeight(69);
      await tester.pump();

      expect(app.hideButton, findsNothing);
      expect(
        tester.getBottomLeft(find.byKey(KeyboardPage.emptyArea)).dy,
        600 - 69,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('is not added on Android, which has its own', (tester) async {
      final app = KeyboardPage(tester);
      await app.open();
      app.setKeyboardHeight(300);
      await tester.pump();

      expect(app.hideButton, findsNothing);
      expect(
        tester.getBottomLeft(find.byKey(KeyboardPage.emptyArea)).dy,
        600 - 300,
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
