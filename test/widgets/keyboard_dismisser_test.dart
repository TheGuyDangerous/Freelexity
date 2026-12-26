import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/widgets/keyboard_dismisser.dart';

void main() {
  late TextEditingController controller;
  late int buttonTaps;
  const page = Key('page');

  setUp(() {
    controller = TextEditingController();
    buttonTaps = 0;
  });

  tearDown(() => controller.dispose());

  /// A screen with a field in the middle and a button at the top.
  Future<void> pumpApp(WidgetTester tester, {Locale? locale}) =>
      tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: L10n.delegates,
          supportedLocales: L10n.supportedLocales,
          builder: (context, child) => KeyboardDismisser(child: child!),
          home: Scaffold(
            body: Column(
              children: [
                ElevatedButton(
                  onPressed: () => buttonTaps++,
                  child: const Text('Button'),
                ),
                const SizedBox(height: 150),
                TextField(controller: controller, minLines: 1, maxLines: 4),
                const Expanded(
                  child: SizedBox.expand(
                    key: page,
                    child: ColoredBox(color: Colors.teal),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  bool focused(WidgetTester tester) => tester
      .state<EditableTextState>(find.byType(EditableText))
      .widget
      .focusNode
      .hasFocus;

  Future<void> openKeyboard(WidgetTester tester) async {
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(seconds: 1));
    expect(focused(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  }

  /// Puts an on-screen keyboard of [height] logical pixels on the screen.
  void setKeyboardHeight(WidgetTester tester, double height) {
    tester.view.viewInsets = FakeViewPadding(
      bottom: height * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
  }

  Finder hideButton() => find.bySemanticsLabel('Hide keyboard');

  group('touching outside the field', () {
    testWidgets('closes the keyboard', (tester) async {
      await pumpApp(tester);
      await openKeyboard(tester);

      await tester.tap(find.byKey(page));
      await tester.pump();

      expect(focused(tester), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    }, variant: TargetPlatformVariant.mobile());

    testWidgets('still presses the button that was touched', (tester) async {
      await pumpApp(tester);
      await openKeyboard(tester);

      await tester.tap(find.text('Button'));
      await tester.pump();

      expect(buttonTaps, 1);
      expect(focused(tester), isFalse);
    });

    testWidgets('a touch in the field keeps the keyboard', (tester) async {
      await pumpApp(tester);
      await openKeyboard(tester);

      await tester.tap(find.byType(TextField));
      await tester.pump(const Duration(seconds: 1));

      expect(focused(tester), isTrue);
    });
  });

  group('swiping from the field', () {
    testWidgets('down closes the keyboard', (tester) async {
      await pumpApp(tester);
      await openKeyboard(tester);

      await tester.drag(find.byType(TextField), const Offset(5, 80));
      await tester.pump();

      expect(focused(tester), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    for (final (name, offset) in [
      ('up', const Offset(0, -80)),
      ('sideways', const Offset(120, 40)),
      ('down a little', const Offset(0, 25)),
    ]) {
      testWidgets('$name keeps the keyboard', (tester) async {
        await pumpApp(tester);
        await openKeyboard(tester);

        await tester.drag(find.byType(TextField), offset);
        await tester.pump(const Duration(seconds: 1));

        expect(focused(tester), isTrue);
      });
    }

    testWidgets('scrolling inside a long text keeps the keyboard', (
      tester,
    ) async {
      controller.text = List.filled(12, 'line').join('\n');
      await pumpApp(tester);
      await openKeyboard(tester);
      final field = tester.getRect(find.byType(TextField));

      await tester.dragFrom(
        field.topCenter + const Offset(0, 5),
        const Offset(0, 60),
      );
      await tester.pump(const Duration(seconds: 1));

      expect(focused(tester), isTrue);
    });

    testWidgets('a long press that moves the cursor keeps the keyboard', (
      tester,
    ) async {
      controller.text = 'some words';
      await pumpApp(tester);
      await openKeyboard(tester);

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

      expect(focused(tester), isTrue);
    });

    testWidgets('dragging a selection keeps the keyboard', (tester) async {
      controller.text = 'some words';
      await pumpApp(tester);
      await openKeyboard(tester);
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 4,
      );
      await tester.pump();

      await tester.drag(find.byType(TextField), const Offset(0, 80));
      await tester.pump(const Duration(seconds: 1));

      expect(focused(tester), isTrue);
    });
  });

  group('the hide keyboard button', () {
    testWidgets('is named in the app language', (tester) async {
      await pumpApp(tester, locale: const Locale('fr'));
      await openKeyboard(tester);
      setKeyboardHeight(tester, 300);
      await tester.pump();

      expect(find.bySemanticsLabel('Masquer le clavier'), findsOneWidget);
      expect(hideButton(), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('sits above the keyboard and closes it', (tester) async {
      await pumpApp(tester);
      await openKeyboard(tester);
      expect(hideButton(), findsNothing);

      setKeyboardHeight(tester, 300);
      await tester.pump();

      expect(tester.getBottomLeft(hideButton()).dy, 600 - 300);
      // The page ends where the bar starts, so nothing is hidden under it.
      expect(
        tester.getBottomLeft(find.byKey(page)).dy,
        600 - 300 - KeyboardDismisser.barHeight,
      );

      await tester.tap(hideButton());
      await tester.pump();
      expect(focused(tester), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);

      setKeyboardHeight(tester, 0);
      await tester.pump();
      expect(hideButton(), findsNothing);
      expect(tester.getBottomLeft(find.byKey(page)).dy, 600);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    // VoiceOver presses it without touching the screen, so the touch outside
    // the field does not close the keyboard then.
    testWidgets('works with a screen reader', (tester) async {
      await pumpApp(tester);
      await openKeyboard(tester);
      setKeyboardHeight(tester, 300);
      await tester.pump();

      tester.semantics.tap(find.semantics.byLabel('Hide keyboard'));
      await tester.pump();

      expect(focused(tester), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('is not there for a hardware keyboard shortcut bar', (
      tester,
    ) async {
      await pumpApp(tester);
      setKeyboardHeight(tester, 69);
      await tester.pump();

      expect(hideButton(), findsNothing);
      expect(tester.getBottomLeft(find.byKey(page)).dy, 600 - 69);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('is not added on Android, which has its own', (tester) async {
      await pumpApp(tester);
      setKeyboardHeight(tester, 300);
      await tester.pump();

      expect(hideButton(), findsNothing);
      expect(tester.getBottomLeft(find.byKey(page)).dy, 600 - 300);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  testWidgets('the keyboard stays closed after coming back to a screen', (
    tester,
  ) async {
    await pumpApp(tester);
    await openKeyboard(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    dismissKeyboard();
    unawaited(
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold())),
    );
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();

    expect(focused(tester), isFalse);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
