// Whether saved API keys work is said where the user can read it.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_phone.dart';
import '../../helpers/pump.dart';

void main() {
  testWidgets(
    'the result of the key check is above the open keyboard',
    (tester) => ignoringListTileInk(() async {
      final phone = FakePhone(tester);
      await phone.openApp();
      await tester.tap(find.text('Settings'));
      await phone.settle();
      await phone.openKeyboard(find.byType(TextField).first);
      await tester.enterText(find.byType(TextField).first, '');
      await phone.settle();

      // As VoiceOver does it: without a touch, which closes the keyboard.
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Save & Validate'),
          )
          .onPressed!();
      await phone.settle();

      expect(phone.keyboardOpen, isTrue);
      expect(
        phone.isInView(find.text('One or more API keys are invalid')),
        isTrue,
      );
      // Long enough to read.
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('One or more API keys are invalid'), findsOneWidget);
      await phone.closeApp();
      // This screen has layout complaints of its own in tests.
      tester.takeException();
    }),
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
