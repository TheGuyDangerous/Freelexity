import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/api_key_input.dart';

void main() {
  late TextEditingController controller;
  late int changes;

  setUp(() {
    controller = TextEditingController(text: 'saved-key');
    changes = 0;
  });

  tearDown(() => controller.dispose());

  Future<void> pumpInput(WidgetTester tester) {
    return tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ApiKeyInput(
          label: 'Groq API Key',
          controller: controller,
          icon: Icons.key,
          onChanged: () => changes++,
        ),
      ),
    ));
  }

  testWidgets('shows its label, icon and current value', (tester) async {
    await pumpInput(tester);

    expect(find.text('Groq API Key'), findsOneWidget);
    expect(find.byIcon(Icons.key), findsOneWidget);
    expect(find.text('saved-key'), findsOneWidget);
  });

  testWidgets('writes typed text to the controller and reports each change',
      (tester) async {
    await pumpInput(tester);

    await tester.enterText(find.byType(TextField), 'gsk_new');
    await tester.enterText(find.byType(TextField), 'gsk_newer');

    expect(controller.text, 'gsk_newer');
    expect(changes, 2);
  });
}
