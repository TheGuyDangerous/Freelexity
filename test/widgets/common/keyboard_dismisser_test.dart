import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/common/keyboard_dismisser.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home/keyboard_page.dart';

void main() {
  group('touching outside the field', () {
    testWidgets('closes the keyboard', (tester) async {
      final app = KeyboardPage(tester);
      await app.open();
      await app.openKeyboard();

      await tester.tap(find.byKey(KeyboardPage.emptyArea));
      await tester.pump();

      expect(app.focused, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('still presses the button that was touched', (tester) async {
      final app = KeyboardPage(tester);
      await app.open();
      await app.openKeyboard();

      await tester.tap(find.text('Button'));
      await tester.pump();

      expect(app.buttonTaps, 1);
      expect(app.focused, isFalse);
    });

    testWidgets('a touch in the field keeps the keyboard', (tester) async {
      final app = KeyboardPage(tester);
      await app.open();
      await app.openKeyboard();

      await tester.tap(find.byType(TextField));
      await tester.pump(const Duration(seconds: 1));

      expect(app.focused, isTrue);
    });
  });

  testWidgets('the keyboard stays closed after coming back to a screen', (
    tester,
  ) async {
    final app = KeyboardPage(tester);
    await app.open();
    await app.openKeyboard();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    dismissKeyboard();
    unawaited(
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())),
    );
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();

    expect(app.focused, isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
