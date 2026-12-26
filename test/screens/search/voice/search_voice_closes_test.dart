import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/voice_input/voice_search_page.dart';

void main() {
  testWidgets(
    'sending the words so far closes the microphone and searches once',
    (tester) async {
      final phone = await startListening(tester);
      await phone.hear('volcano');
      await tester.tap(sendButton);
      await tester.idle();
      expect(phone.micOn, isFalse);
      await tester.pump();
      expect(startedSearches, findsOneWidget);

      await phone.hear('volcano eruptions', isFinal: true);
      await tester.pump();
      expect(startedSearches, findsOneWidget);
      await phone.closeApp();
    },
    variant: bothPlatforms,
  );

  testWidgets('typing closes the microphone and keeps what is typed', (
    tester,
  ) async {
    final phone = await startListening(tester);
    await phone.hear('volcano');
    await tester.enterText(questionField, 'volcanoes in');
    await tester.pump();
    expect(phone.micOn, isFalse);
    expect(stopButton, findsNothing);

    await phone.hear('volcano eruptions', isFinal: true);
    await tester.pump(const Duration(seconds: 5));
    expect(fieldText(tester), 'volcanoes in');
    expect(startedSearches, findsNothing);
    await phone.closeApp();
  }, variant: bothPlatforms);

  testWidgets('another screen on top closes the microphone', (tester) async {
    final phone = await startListening(tester);
    await phone.hear('volcano');
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(MaterialPageRoute<void>(builder: (_) => const Scaffold())),
    );
    await phone.settle();
    expect(phone.micOn, isFalse);
    expect(startedSearches, findsNothing);
    await phone.closeApp();
  }, variant: bothPlatforms);
}
