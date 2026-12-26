import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';

void main() {
  testWidgets('"Settings saved" is above the open keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await tester.tap(find.text('Settings'));
    await phone.settle();
    await tester.ensureVisible(find.text('Incognito Mode'));
    await tester.tap(find.text('Incognito Mode'));
    await phone.settle();
    await tester.ensureVisible(find.byKey(const Key('claude-key')));
    await phone.settle();
    await phone.openKeyboard(find.byKey(const Key('claude-key')));

    tester
        .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Save'))
        .onPressed!();
    await phone.settle();

    expect(phone.keyboardOpen, isTrue);
    expect(phone.isInView(find.text('Settings saved')), isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Settings saved'), findsOneWidget);
    await phone.closeApp();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
