import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';

import '../app/fake_phone.dart';

const bothPlatforms = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.android,
});
final questionField = find.byType(TextField);
final microphone = find.byIcon(Iconsax.microphone);
final stopButton = find.byIcon(Iconsax.stop_circle);
final sendButton = find.byIcon(Iconsax.send_1);
final startedSearches = find.byType(ThreadLoadingScreen, skipOffstage: false);

Future<FakePhone> startListening(WidgetTester tester) async {
  final phone = FakePhone(tester);
  await phone.openApp();
  expect(phone.micOn, isFalse);
  await tester.tap(microphone);
  await tester.pump();
  expect(phone.micOn, isTrue);
  expect(stopButton, findsOneWidget);
  return phone;
}

String fieldText(WidgetTester tester) =>
    tester.widget<TextField>(questionField).controller!.text;
