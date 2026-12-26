import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/library/library_screen.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../app/fake_phone.dart';

final iPhoneOnly = TargetPlatformVariant.only(TargetPlatform.iOS);
final keyboardField = find.byType(TextField);
final threadLoading = find.byType(ThreadLoadingScreen, skipOffstage: false);
final hideButton = find.byIcon(Icons.keyboard_hide_outlined);

Future<void> scrollWithTrackpad(WidgetTester tester, Finder finder) async {
  final trackpad = await tester.createGesture(kind: PointerDeviceKind.trackpad);
  await trackpad.panZoomStart(tester.getCenter(finder));
  for (var y = 0.0; y > -100; y -= 20) {
    await trackpad.panZoomUpdate(
      tester.getCenter(finder),
      pan: Offset(0, y - 20),
    );
    await tester.pump();
  }
  await trackpad.panZoomEnd();
}

Future<void> expectNavigationWorks(FakePhone phone) async {
  final tester = phone.tester;
  expect(phone.keyboardOpen, isFalse);
  expect(phone.isInView(find.byType(NavigationBar)), isTrue);
  await tester.tap(find.text('Library'));
  await phone.settle();
  expect(find.byType(LibraryScreen), findsOneWidget);
}
