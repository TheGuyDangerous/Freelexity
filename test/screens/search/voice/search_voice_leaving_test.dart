import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/voice_input/voice_search_page.dart';

void main() {
  testWidgets('switching to another tab closes the microphone', (tester) async {
    final phone = await startListening(tester);
    await phone.hear('volcano');
    await tester.tap(find.text('Library'));
    await phone.settle();
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(phone.micOn, isFalse);

    await tester.tap(find.text('Search'));
    await phone.settle();
    expect(find.text('volcano'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(microphone);
    await tester.pump();
    await phone.hear('rainbows');
    await tester.pump(const Duration(seconds: 3));
    expect(phone.micOn, isFalse);
    await phone.hear('rainbows', isFinal: true);
    await tester.pump();
    expect(startedSearches, findsOneWidget);
    await phone.closeApp();
  }, variant: bothPlatforms);

  testWidgets('leaving the app closes the microphone, a system question not', (
    tester,
  ) async {
    final phone = await startListening(tester);
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(phone.micOn, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.idle();
    expect(phone.micOn, isFalse);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 5));
    expect(startedSearches, findsNothing);
    expect(microphone, findsOneWidget);
    await phone.closeApp();
  }, variant: bothPlatforms);
}
