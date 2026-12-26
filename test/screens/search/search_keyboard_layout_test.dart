import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/home/keyboard_cases.dart';

void main() {
  for (final (name, screen, keyboard) in [
    ('iPhone 15 Pro Max', const Size(430, 932), 336.0),
    ('iPhone SE', const Size(375, 667), 260.0),
    ('iPhone in landscape', const Size(844, 390), 209.0),
  ]) {
    testWidgets('nothing overflows with the keyboard open on an $name', (
      tester,
    ) async {
      final phone = FakePhone(tester);
      await phone.openApp(screen: screen, keyboard: keyboard);
      expect(tester.takeException(), isNull);

      await phone.openKeyboard(keyboardField);
      await tester.enterText(keyboardField, 'one\ntwo');
      await phone.settle();

      expect(tester.takeException(), isNull);
      expect(phone.isInView(find.byType(CustomSearchBar)), isTrue);
      await phone.closeApp();
    }, variant: iPhoneOnly);
  }
}
