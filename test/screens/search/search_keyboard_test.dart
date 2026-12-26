import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/home/keyboard_cases.dart';

void main() {
  for (final (name, dismiss) in <(String, Future<void> Function(WidgetTester))>[
    (
      'swiping down from the search bar',
      (tester) => tester.drag(keyboardField, const Offset(0, 120)),
    ),
    (
      'swiping down on the page',
      (tester) => tester.drag(
        find.text('Where knowledge begins'),
        const Offset(0, 120),
      ),
    ),
    (
      'tapping the page',
      (tester) => tester.tap(find.text('Where knowledge begins')),
    ),
    ('the hide keyboard button', (tester) => tester.tap(hideButton)),
  ]) {
    testWidgets('$name closes the keyboard and frees the navigation bar', (
      tester,
    ) async {
      final phone = FakePhone(tester);
      await phone.openApp();
      await phone.openKeyboard(keyboardField);
      expect(phone.isInView(find.byType(NavigationBar)), isFalse);
      expect(phone.isInView(find.byType(CustomSearchBar)), isTrue);

      await dismiss(tester);
      await phone.settle();

      await expectNavigationWorks(phone);
      await phone.closeApp();
    }, variant: iPhoneOnly);
  }
}
