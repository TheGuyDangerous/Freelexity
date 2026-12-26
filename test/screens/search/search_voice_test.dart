// Voice search on the search screen, with the speech plugin's own Dart code
// and a fake phone behind it.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/widgets/search/voice_problem_message.dart';
import 'package:iconsax/iconsax.dart';

import '../../helpers/fake_phone.dart';

void main() {
  const platforms = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });
  final field = find.byType(TextField);
  final microphone = find.byIcon(Iconsax.microphone);
  final stop = find.byIcon(Iconsax.stop_circle);
  final send = find.byIcon(Iconsax.send_1);

  /// Searches that were started, also ones hidden below another.
  final searches = find.byType(ThreadLoadingScreen, skipOffstage: false);

  Future<FakePhone> startListening(WidgetTester tester) async {
    final phone = FakePhone(tester);
    await phone.openApp();
    expect(phone.micOn, isFalse);
    await tester.tap(microphone);
    await tester.pump();
    expect(phone.micOn, isTrue);
    expect(stop, findsOneWidget);
    return phone;
  }

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(field).controller!.text;

  testWidgets('the stop button stays when words appear, and stops', (
    tester,
  ) async {
    final phone = await startListening(tester);
    await phone.hear('who owns');
    expect(fieldText(tester), 'who owns');
    expect(stop, findsOneWidget);
    expect(send, findsOneWidget);

    await tester.tap(stop);
    await tester.pump();
    expect(phone.micOn, isFalse);
    expect(stop, findsNothing);
    expect(searches, findsNothing);

    await phone.hear('who owns Antarctica', isFinal: true);
    await tester.pump();
    expect(searches, findsOneWidget);
    expect(
      tester.widget<ThreadLoadingScreen>(searches).query,
      'who owns Antarctica',
    );
    await phone.closeApp();
  }, variant: platforms);

  testWidgets('silence stops it and searches once', (tester) async {
    final phone = await startListening(tester);
    await phone.hear('deep ocean');
    await tester.pump(const Duration(milliseconds: 2900));
    expect(phone.micOn, isTrue);

    await tester.pump(const Duration(milliseconds: 100));
    expect(phone.micOn, isFalse);
    await phone.hear('deep ocean', isFinal: true);
    await tester.pump();
    expect(searches, findsOneWidget);
    await phone.closeApp();
  }, variant: platforms);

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
      tester.widget<ThreadLoadingScreen>(searches).query,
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

    expect(searches, findsNothing);
    expect(find.byType(VoiceProblemMessage), findsOneWidget);
    expect(microphone, findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pump();
    expect(find.byType(VoiceProblemMessage), findsNothing);
    await phone.closeApp();
  }, variant: platforms);

  testWidgets(
    'sending the words so far closes the microphone and searches once',
    (tester) async {
      final phone = await startListening(tester);
      await phone.hear('volcano');
      await tester.tap(send);
      // At once: words that still come in must not start another search.
      await tester.idle();
      expect(phone.micOn, isFalse);
      await tester.pump();
      expect(searches, findsOneWidget);

      await phone.hear('volcano eruptions', isFinal: true);
      await tester.pump();
      expect(searches, findsOneWidget);
      await phone.closeApp();
    },
    variant: platforms,
  );

  testWidgets('typing closes the microphone and keeps what is typed', (
    tester,
  ) async {
    final phone = await startListening(tester);
    await phone.hear('volcano');
    await tester.enterText(field, 'volcanoes in');
    await tester.pump();
    expect(phone.micOn, isFalse);
    expect(stop, findsNothing);

    await phone.hear('volcano eruptions', isFinal: true);
    await tester.pump(const Duration(seconds: 5));
    expect(fieldText(tester), 'volcanoes in');
    expect(searches, findsNothing);
    await phone.closeApp();
  }, variant: platforms);

  testWidgets('switching to another tab closes the microphone', (tester) async {
    final phone = await startListening(tester);
    await phone.hear('volcano');
    await tester.tap(find.text('Library'));
    await phone.settle();
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(phone.micOn, isFalse);

    // Coming back, voice search works again on the same plugin.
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
    expect(searches, findsOneWidget);
    await phone.closeApp();
  }, variant: platforms);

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
    expect(searches, findsNothing);
    await phone.closeApp();
  }, variant: platforms);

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
    expect(searches, findsNothing);
    expect(microphone, findsOneWidget);
    await phone.closeApp();
  }, variant: platforms);
}
