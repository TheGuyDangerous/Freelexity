import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/home/keyboard_page.dart';

void main() {
  group('swiping from the field', () {
    testWidgets('down closes the keyboard', (tester) async {
      final app = KeyboardPage(tester);
      await app.open();
      await app.openKeyboard();

      await tester.drag(find.byType(TextField), const Offset(5, 80));
      await tester.pump();

      expect(app.focused, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    for (final (name, offset) in [
      ('up', const Offset(0, -80)),
      ('sideways', const Offset(120, 40)),
      ('down a little', const Offset(0, 25)),
    ]) {
      testWidgets('$name keeps the keyboard', (tester) async {
        final app = KeyboardPage(tester);
        await app.open();
        await app.openKeyboard();

        await tester.drag(find.byType(TextField), offset);
        await tester.pump(const Duration(seconds: 1));

        expect(app.focused, isTrue);
      });
    }

    testWidgets('scrolling inside a long text keeps the keyboard', (
      tester,
    ) async {
      final app = KeyboardPage(tester);
      app.controller.text = List.filled(12, 'line').join('\n');
      await app.open();
      await app.openKeyboard();
      final field = tester.getRect(find.byType(TextField));

      await tester.dragFrom(
        field.topCenter + const Offset(0, 5),
        const Offset(0, 60),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(app.focused, isTrue);
    });

    testWidgets('a long press that moves the cursor keeps the keyboard', (
      tester,
    ) async {
      final app = KeyboardPage(tester);
      app.controller.text = 'some words';
      await app.open();
      await app.openKeyboard();

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(TextField)),
      );
      await tester.pump(const Duration(seconds: 1));
      await finger.moveBy(
        const Offset(0, 80),
        timeStamp: const Duration(seconds: 1),
      );
      await finger.up();
      await tester.pump(const Duration(seconds: 1));

      expect(app.focused, isTrue);
    });

    testWidgets('dragging a selection keeps the keyboard', (tester) async {
      final app = KeyboardPage(tester);
      app.controller.text = 'some words';
      await app.open();
      await app.openKeyboard();
      app.controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 4,
      );
      await tester.pump();

      await tester.drag(find.byType(TextField), const Offset(0, 80));
      await tester.pump(const Duration(seconds: 1));

      expect(app.focused, isTrue);
    });
  });
}
