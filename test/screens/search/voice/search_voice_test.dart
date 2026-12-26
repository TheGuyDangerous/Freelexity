import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/widgets/search/voice_problem_message.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/voice_input/voice_search_page.dart';

void main() {
  testWidgets('the stop button stays when words appear, and stops', (
    tester,
  ) async {
    final phone = await startListening(tester);
    await phone.hear('who owns');
    expect(fieldText(tester), 'who owns');
    expect(stopButton, findsOneWidget);
    expect(sendButton, findsOneWidget);

    await tester.tap(stopButton);
    await tester.pump();
    expect(phone.micOn, isFalse);
    expect(stopButton, findsNothing);
    expect(startedSearches, findsNothing);

    await phone.hear('who owns Antarctica', isFinal: true);
    await tester.pump();
    expect(startedSearches, findsOneWidget);
    expect(
      tester.widget<ThreadLoadingScreen>(startedSearches).query,
      'who owns Antarctica',
    );
    await phone.closeApp();
  }, variant: bothPlatforms);

  testWidgets('silence stops it and searches once', (tester) async {
    final phone = await startListening(tester);
    await phone.hear('deep ocean');
    await tester.pump(const Duration(milliseconds: 2900));
    expect(phone.micOn, isTrue);

    await tester.pump(const Duration(milliseconds: 100));
    expect(phone.micOn, isFalse);
    await phone.hear('deep ocean', isFinal: true);
    await tester.pump();
    expect(startedSearches, findsOneWidget);
    await phone.closeApp();
  }, variant: bothPlatforms);

  testWidgets('words from before a pause are searched too', (tester) async {
    final phone = await startListening(tester);
    await phone.hear('who owns');
    await tester.pump(const Duration(seconds: 2));
    await phone.hear('Antarctica', phrases: ['who owns', 'Antarctica']);
    expect(fieldText(tester), 'who owns Antarctica');

    await tester.pump(const Duration(seconds: 3));
    expect(phone.micOn, isFalse);
    await phone.hear(
      'Antarctica',
      phrases: ['who owns', 'Antarctica'],
      isFinal: true,
    );
    await tester.pump();
    expect(
      tester.widget<ThreadLoadingScreen>(startedSearches).query,
      'who owns Antarctica',
    );
    await phone.closeApp();
  }, variant: const TargetPlatformVariant({TargetPlatform.iOS}));

  testWidgets('saying nothing stops it with a message and no search', (
    tester,
  ) async {
    final phone = await startListening(tester);
    await tester.pump(const Duration(seconds: 5));
    expect(phone.micOn, isFalse);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump();

    expect(startedSearches, findsNothing);
    expect(find.byType(VoiceProblemMessage), findsOneWidget);
    expect(microphone, findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pump();
    expect(find.byType(VoiceProblemMessage), findsNothing);
    await phone.closeApp();
  }, variant: bothPlatforms);
}
