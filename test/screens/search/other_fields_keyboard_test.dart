import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/library/history_list.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/home/keyboard_cases.dart';

void main() {
  testWidgets('the API key fields let go of the keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await tester.tap(find.text('Settings'));
    await phone.settle();
    tester.takeException();
    final scrollView = find.byType(SingleChildScrollView).first;

    await phone.openKeyboard(keyboardField.first);
    await tester.tap(hideButton);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);

    await phone.openKeyboard(keyboardField.first);
    await scrollWithTrackpad(tester, scrollView);
    await phone.settle();
    tester.takeException();

    await expectNavigationWorks(phone);
    await phone.closeApp();
  }, variant: iPhoneOnly);

  testWidgets('the follow-up field lets go of the keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => ThreadScreen(
                query: 'volcano',
                searchResults: const [],
                summary: 'Hot. ' * 400,
              ),
            ),
          ),
    );
    await phone.settle();

    await phone.openKeyboard(keyboardField);
    await tester.tap(hideButton);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);

    await phone.openKeyboard(keyboardField);
    await scrollWithTrackpad(tester, find.byType(SingleChildScrollView).last);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);
    await phone.closeApp();
  }, variant: iPhoneOnly);

  testWidgets('the library search lets go of the keyboard', (tester) async {
    final phone = FakePhone(
      tester,
      settings: {
        'search_history': [
          for (var i = 10; i < 40; i++)
            '{"query":"search $i","timestamp":"20$i-01-01T10:00:00"}',
        ],
      },
    );
    await phone.openApp();
    await tester.tap(find.text('Library'));
    await phone.settle();
    await tester.tap(
      find.descendant(
        of: find.byType(LibraryScreen),
        matching: find.byIcon(Iconsax.search_normal),
      ),
    );
    await phone.settle();
    expect(phone.keyboardOpen, isTrue);

    await scrollWithTrackpad(tester, find.byType(HistoryList));
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);

    await phone.openKeyboard(keyboardField);
    await tester.tap(hideButton);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);
    await phone.closeApp();
  }, variant: iPhoneOnly);
}
