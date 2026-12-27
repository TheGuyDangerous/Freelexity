import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/thread/live_thread.dart';

void main() {
  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);
  late List<MethodCall> tts;
  late List<MethodCall> session;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    tts = mockTtsChannel();
    session = mockAudioSessionChannel();
  });

  Future<void> startReading(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ThreadScreen(
          query: 'jaguar',
          searchResults: [],
          summary: 'A big cat.',
        ),
      ),
    );
    await settleThread(tester);
    tts.clear();
    await tester.tap(find.byIcon(Iconsax.volume_high));
    await settleThread(tester);
  }

  testWidgets('the speaker button reads the answer', (tester) async {
    await startReading(tester);

    expect(tts.last.method, 'speak');
    expect(tts.last.arguments, 'A big cat.');
    expect(session, isEmpty);
  }, variant: iOS);

  testWidgets('stopping halfway gives the sound back to other apps', (
    tester,
  ) async {
    await startReading(tester);

    await tester.tap(find.byIcon(Iconsax.volume_slash));
    await settleThread(tester);

    expect(tts.last.method, 'stop');
    expect(session.single.method, 'release');
    expect(find.byIcon(Iconsax.volume_high), findsOneWidget);
  }, variant: iOS);
}
