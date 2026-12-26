import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/widgets/common/keyboard_dismisser.dart';
import 'package:material_ui/material_ui.dart';

class KeyboardPage {
  static const Key emptyArea = Key('page');

  final WidgetTester tester;
  final TextEditingController controller = TextEditingController();
  int buttonTaps = 0;

  KeyboardPage(this.tester) {
    addTearDown(controller.dispose);
  }

  bool get focused => tester
      .state<EditableTextState>(find.byType(EditableText))
      .widget
      .focusNode
      .hasFocus;

  Finder get hideButton => find.bySemanticsLabel('Hide keyboard');

  Future<void> open({Locale? locale}) => tester.pumpWidget(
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
                key: emptyArea,
                child: ColoredBox(color: Colors.teal),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> openKeyboard() async {
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(seconds: 1));
    expect(focused, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  }

  void setKeyboardHeight(double height) {
    tester.view.viewInsets = FakeViewPadding(
      bottom: height * tester.view.devicePixelRatio,
    );
    addTearDown(tester.view.resetViewInsets);
  }
}
