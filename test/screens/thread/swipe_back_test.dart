// The ways back that iPhone users expect. Android has the system back button.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:iconsax/iconsax.dart';

import '../../helpers/fake_phone.dart';
import '../../helpers/fake_search_service.dart';

void main() {
  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);

  Future<void> swipeBack(FakePhone phone) async {
    await phone.tester.dragFrom(const Offset(5, 300), const Offset(300, 0));
    await phone.settle();
  }

  testWidgets('a swipe from the edge leaves a search', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await tester.enterText(find.byType(TextField), 'deep ocean');
    await tester.pump();
    await tester.tap(find.byIcon(Iconsax.send_1));
    await phone.settle();
    expect(find.byType(ThreadLoadingScreen), findsOneWidget);

    await swipeBack(phone);

    expect(find.byType(ThreadLoadingScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await phone.closeApp();
  }, variant: iOS);

  testWidgets('a swipe from the edge leaves a search for a suggestion', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await tester.tap(
      find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(InkWell),
          )
          .hitTestable()
          .first,
    );
    await phone.settle();
    expect(find.byType(ThreadLoadingScreen), findsOneWidget);

    await swipeBack(phone);

    expect(find.byType(ThreadLoadingScreen), findsNothing);
    await phone.closeApp();
  }, variant: iOS);

  testWidgets('a swipe from the edge leaves an answer', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    final service = FakeSearchService();
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  ThreadLoadingScreen(query: 'jaguar', searchService: service),
            ),
          ),
    );
    await phone.settle();
    service.answer('jaguar');
    await phone.settle();
    expect(find.byType(ThreadScreen), findsOneWidget);

    await swipeBack(phone);

    expect(find.byType(ThreadScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await phone.closeApp();
  }, variant: iOS);

  testWidgets('a swipe right after the close button only closes the answer', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => const ThreadScreen(
                query: 'jaguar',
                searchResults: [],
                summary: 'A big cat.',
              ),
            ),
          ),
    );
    await phone.settle();

    // The button fades the answer out before it closes it.
    await tester.tap(find.byIcon(Iconsax.close_square));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await swipeBack(phone);

    expect(find.byType(ThreadScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await phone.closeApp();
  }, variant: iOS);
}
