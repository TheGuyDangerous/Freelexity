import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/app/fake_phone.dart';
import '../../helpers/app/swipe_back.dart';

void main() {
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
  }, variant: onlyIOS);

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
  }, variant: onlyIOS);
}
