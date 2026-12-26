import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/services/search/shared_search_state.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/pictures.dart';
import 'helpers/simulator.dart';
import 'helpers/stand_in_google.dart';
import 'helpers/stand_in_writer.dart';

void main() {
  prepareSimulator();

  testWidgets('a search goes on after the check', (tester) async {
    final writer = await StandInWriter.start();
    addTearDown(writer.close);
    final google = StandInGoogle();
    sharedGoogleSearch = google.service;
    SharedPreferences.setMockInitialValues({
      'first_launch': false,
      'isDarkMode': !const bool.fromEnvironment('LIGHT'),
      ...writer.settings,
    });
    Future<void> waitFor(Finder finder) =>
        waitUntil(tester, '$finder', () => finder.evaluate().isNotEmpty);
    Future<void> wait(String text) => waitFor(find.textContaining(text));

    app.main();
    await waitFor(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'How fast is a jaguar?');
    await tester.pump();
    await tester.tap(find.byIcon(Iconsax.send_1));
    await wait('Just a quick check');
    await showStep(tester, 'check');
    await google.tickTheBox();
    await showStep(tester, 'grid');

    await tester.ensureVisible(find.text('Cancel'));
    await tester.pump();
    await tester.tap(find.text('Cancel'));
    await wait('Your question is safe');
    await showStep(tester, 'paused');
    await tester.tap(find.text('Try again'));
    await wait('Just a quick check');

    await google.showCheck();
    await wait('One more');
    await showStep(tester, 'again');
    debugPrint('SHOW solved');
    await google.solve();
    await wait('All set');
    await waitFor(find.byType(ThreadScreen));
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();
    await showStep(tester, 'thread');
    expect(writer.prompts.first, contains('80 km/h'));
    expect(find.text('en.wikipedia.org'), findsOneWidget);

    google.asksForCheck = true;
    await tester.enterText(find.byType(TextField), 'Where do they live?');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await wait('Just a quick check');
    for (var i = 0; i < 3; i++) {
      await google.showCheck();
      await tester.pump(const Duration(seconds: 1));
    }
    await wait("Let's leave it");
    await showStep(tester, 'stopped');
    await tester.tap(find.text('Try again later'));
    await wait('Your question is safe');
    await showStep(tester, 'follow-up');
  });
}
