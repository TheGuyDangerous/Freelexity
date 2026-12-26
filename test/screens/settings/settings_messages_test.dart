import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';

void main() {
  testWidgets('the result of the key check is above the open keyboard', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await tester.tap(find.text('Settings'));
    await phone.settle();
    final groqKey = find.widgetWithText(TextField, 'Groq API Key');
    await phone.openKeyboard(groqKey);
    await tester.enterText(groqKey, 'x');
    await tester.enterText(groqKey, '');
    await phone.settle();

    tester
        .widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'Save & Validate'),
        )
        .onPressed!();
    await phone.settle();

    expect(phone.keyboardOpen, isTrue);
    expect(phone.isInView(find.text('Groq API key is invalid')), isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Groq API key is invalid'), findsOneWidget);
    await phone.closeApp();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
