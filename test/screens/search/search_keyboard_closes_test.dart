import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/search/search_screen.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/home/keyboard_cases.dart';

void main() {
  testWidgets('a suggestion can be tapped while the keyboard is open', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await phone.openKeyboard(keyboardField);

    final suggestion = find
        .descendant(
          of: find.byType(ListView).first,
          matching: find.byType(InkWell),
        )
        .hitTestable()
        .first;
    final text = tester
        .widget<Text>(
          find.descendant(of: suggestion, matching: find.byType(Text)).last,
        )
        .data;
    await tester.tap(suggestion);
    await tester.pump();

    expect(phone.keyboardOpen, isFalse);
    expect(tester.widget<ThreadLoadingScreen>(threadLoading).query, text);
    await phone.closeApp();
  }, variant: iPhoneOnly);

  testWidgets('searching closes the keyboard for good', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await phone.openKeyboard(keyboardField);
    await tester.enterText(keyboardField, 'deep ocean');
    await tester.pump();

    tester
        .widget<IconButton>(find.widgetWithIcon(IconButton, Iconsax.send_1))
        .onPressed!();
    await tester.pump();
    expect(threadLoading, findsOneWidget);
    expect(phone.keyboardOpen, isFalse);

    tester
        .state<NavigatorState>(find.byType(Navigator))
        .popUntil((route) => route.isFirst);
    await phone.settle();
    expect(find.byType(SearchScreen), findsOneWidget);
    expect(phone.keyboardOpen, isFalse);
    await phone.closeApp();
  }, variant: iPhoneOnly);

  testWidgets('scrolling the search page closes the keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp(screen: const Size(375, 667), keyboard: 260);
    await phone.openKeyboard(keyboardField);

    await scrollWithTrackpad(tester, find.byType(CustomScrollView));
    await phone.settle();

    expect(phone.keyboardOpen, isFalse);
    await phone.closeApp();
  }, variant: iPhoneOnly);
}
