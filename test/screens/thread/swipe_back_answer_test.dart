import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/thread/fake_search_service.dart';
import '../../helpers/app/swipe_back.dart';

void main() {
  testWidgets('a swipe from the edge leaves an answer', (tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    final service = FakeSearchService();
    await openPage(
      phone,
      ThreadLoadingScreen(query: 'jaguar', searchService: service),
    );
    service.answer('jaguar');
    await phone.settle();
    expect(find.byType(ThreadScreen), findsOneWidget);

    await swipeBack(phone);

    expect(find.byType(ThreadScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await phone.closeApp();
  }, variant: onlyIOS);

  testWidgets('a swipe right after the close button only closes the answer', (
    tester,
  ) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    await openPage(
      phone,
      const ThreadScreen(
        query: 'jaguar',
        searchResults: [],
        summary: 'A big cat.',
      ),
    );

    await tester.tap(find.byIcon(Iconsax.close_square));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await swipeBack(phone);

    expect(find.byType(ThreadScreen), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
    await phone.closeApp();
  }, variant: onlyIOS);
}
