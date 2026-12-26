import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/search/api_key_input.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late TextEditingController controller;
  late int changes;

  setUp(() {
    controller = TextEditingController(text: 'saved-key');
    changes = 0;
  });

  tearDown(() => controller.dispose());

  Future<void> pumpInput(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ApiKeyInput(
            label: 'Claude API Key',
            controller: controller,
            icon: Icons.key,
            onChanged: () => changes++,
          ),
        ),
      ),
    );
  }

  testWidgets('shows its label, icon and current value', (tester) async {
    await pumpInput(tester);

    expect(find.text('Claude API Key'), findsOneWidget);
    expect(find.byIcon(Icons.key), findsOneWidget);
    expect(find.text('saved-key'), findsOneWidget);
  });

  testWidgets('writes typed text to the controller and reports each change', (
    tester,
  ) async {
    await pumpInput(tester);

    await tester.enterText(find.byType(TextField), 'sk_new');
    await tester.enterText(find.byType(TextField), 'sk_newer');

    expect(controller.text, 'sk_newer');
    expect(changes, 2);
  });

  testWidgets('tells the keyboard to leave a typed key alone', (tester) async {
    await pumpInput(tester);
    await tester.showKeyboard(find.byType(TextField));

    final keyboard = tester.testTextInput.setClientArgs!;
    expect(keyboard['autocorrect'], isFalse);
    expect(keyboard['enableSuggestions'], isFalse);
    expect(keyboard['smartDashesType'], '${SmartDashesType.disabled.index}');
    expect(keyboard['smartQuotesType'], '${SmartQuotesType.disabled.index}');
  });
}
