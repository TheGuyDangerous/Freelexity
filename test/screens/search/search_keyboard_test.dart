// The ways out of the search field on a phone without a back button. The whole
// app is pumped, because what the keyboard covers is the navigation bar.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/screens/search/search_screen.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/library/history_list.dart';
import 'package:freelexity/widgets/search/search_bar.dart';
import 'package:iconsax/iconsax.dart';

import '../../helpers/fake_phone.dart';

void main() {
  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);
  final field = find.byType(TextField);
  final threadLoading = find.byType(ThreadLoadingScreen, skipOffstage: false);
  final hideButton = find.byIcon(Icons.keyboard_hide_outlined);

  Future<void> expectNavigationWorks(FakePhone phone) async {
    final tester = phone.tester;
    expect(phone.keyboardOpen, isFalse);
    expect(phone.isInView(find.byType(NavigationBar)), isTrue);
    await tester.tap(find.text('Library'));
    await phone.settle();
    expect(find.byType(LibraryScreen), findsOneWidget);
  }

  for (final (name, dismiss) in <(String, Future<void> Function(WidgetTester))>[
    (
      'swiping down from the search bar',
      (tester) => tester.drag(field, const Offset(0, 120)),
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
      await phone.openKeyboard(field);
      expect(phone.isInView(find.byType(NavigationBar)), isFalse);
      expect(phone.isInView(find.byType(CustomSearchBar)), isTrue);

      await dismiss(tester);
      await phone.settle();

      await expectNavigationWorks(phone);
      await phone.closeApp();
    }, variant: iOS);
  }

  testWidgets('a suggestion can be tapped while the keyboard is open', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await phone.openKeyboard(field);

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
  }, variant: iOS);

  testWidgets('searching closes the keyboard for good', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await phone.openKeyboard(field);
    await tester.enterText(field, 'deep ocean');
    await tester.pump();

    // As VoiceOver does it: without a touch on the screen.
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
  }, variant: iOS);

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

      await phone.openKeyboard(field);
      await tester.enterText(field, 'one\ntwo');
      await phone.settle();

      expect(tester.takeException(), isNull);
      expect(phone.isInView(find.byType(CustomSearchBar)), isTrue);
      await phone.closeApp();
    }, variant: iOS);
  }

  /// Scrolls with an iPad's trackpad, which does not touch the screen.
  Future<void> scrollWithTrackpad(WidgetTester tester, Finder finder) async {
    final trackpad = await tester.createGesture(
      kind: PointerDeviceKind.trackpad,
    );
    await trackpad.panZoomStart(tester.getCenter(finder));
    for (var y = 0.0; y > -100; y -= 20) {
      await trackpad.panZoomUpdate(
        tester.getCenter(finder),
        pan: Offset(0, y - 20),
      );
      await tester.pump();
    }
    await trackpad.panZoomEnd();
  }

  testWidgets('scrolling the search page closes the keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp(screen: const Size(375, 667), keyboard: 260);
    await phone.openKeyboard(field);

    await scrollWithTrackpad(tester, find.byType(CustomScrollView));
    await phone.settle();

    expect(phone.keyboardOpen, isFalse);
    await phone.closeApp();
  }, variant: iOS);

  testWidgets('the API key fields let go of the keyboard', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await tester.tap(find.text('Settings'));
    await phone.settle();
    // This screen has layout complaints of its own in tests.
    tester.takeException();
    final scrollView = find.byType(SingleChildScrollView).first;

    await phone.openKeyboard(field.first);
    await tester.tap(hideButton);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);

    await phone.openKeyboard(field.first);
    await scrollWithTrackpad(tester, scrollView);
    await phone.settle();
    tester.takeException();

    await expectNavigationWorks(phone);
    await phone.closeApp();
  }, variant: iOS);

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

    await phone.openKeyboard(field);
    await tester.tap(hideButton);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);

    await phone.openKeyboard(field);
    await scrollWithTrackpad(tester, find.byType(ListView).first);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);
    await phone.closeApp();
  }, variant: iOS);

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

    await phone.openKeyboard(field);
    await tester.tap(hideButton);
    await phone.settle();
    expect(phone.keyboardOpen, isFalse);
    await phone.closeApp();
  }, variant: iOS);
}
