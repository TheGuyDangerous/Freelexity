import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/home/home_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

import 'pictures.dart';

class RealKeyboard {
  final WidgetTester tester;
  final Finder field = find.byType(TextField);
  final Finder hideButton = find.byIcon(Icons.keyboard_hide_outlined);

  RealKeyboard(this.tester);

  double get height =>
      tester.view.viewInsets.bottom / tester.view.devicePixelRatio;

  double get _screenHeight =>
      tester.view.physicalSize.height / tester.view.devicePixelRatio;

  Future<void> waitUntilOpen() =>
      waitUntil(tester, 'the keyboard opens', () => height > 150);

  Future<void> open() async {
    await tester.tap(field);
    await waitUntilOpen();
    expect(hideButton, findsOneWidget);
    expect(
      tester.getRect(find.byType(HomeNavigationBar)).top,
      greaterThan(_screenHeight - height),
      reason: 'the keyboard covers the navigation bar',
    );
    expect(tester.getRect(field).bottom, lessThan(_screenHeight - height));
  }

  Future<void> expectClosed() async {
    await waitUntil(tester, 'the keyboard closes', () => height == 0);
    expect(hideButton, findsNothing);
    expect(
      tester.getRect(find.byType(HomeNavigationBar)).bottom,
      _screenHeight,
    );
  }
}
