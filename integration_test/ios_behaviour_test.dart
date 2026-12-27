import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/home/home_navigation_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/instant_search.dart';
import 'helpers/simulator.dart';

void main() {
  prepareSimulator();

  testWidgets('a search can always be left', (tester) async {
    SharedPreferences.setMockInitialValues({'first_launch': false});
    app.main();
    final field = find.byType(TextField);
    for (var i = 0; i < 100 && field.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    await tester.enterText(field, 'jaguar');
    await tester.pump();
    await tester.tap(find.byIcon(Iconsax.send_1));
    await settle(tester);
    expect(find.text('Try again'), findsOneWidget);
    await show(tester, 'a failed search');
    await tester.tap(find.byIcon(Iconsax.close_square));
    await settle(tester);
    expect(find.byType(ThreadScreen), findsNothing);
    expect(find.byType(HomeNavigationBar), findsOneWidget);

    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  ThreadScreen(query: 'jaguar', searchService: InstantSearch()),
            ),
          ),
    );
    await settle(tester);
    expect(find.byType(ThreadScreen), findsOneWidget);
    await tester.tap(find.text('Sources'));
    await settle(tester);
    await tester.tap(find.text('example.com'));
    await settle(tester);
    expect(find.text('Visit Website').hitTestable(), findsOneWidget);
    await show(tester, 'source sheet');
    await tester.tapAt(const Offset(200, 100));
    await settle(tester);

    await tester.dragFrom(const Offset(5, 400), const Offset(300, 0));
    await settle(tester);
    expect(find.byType(ThreadScreen), findsNothing);
    expect(find.byType(HomeNavigationBar), findsOneWidget);
    await show(tester, 'home after a swipe back');
  });
}
