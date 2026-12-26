import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// ignore: use_named_constants
const _pause = Duration(seconds: int.fromEnvironment('PAUSE_SECONDS'));

Future<void> showStep(WidgetTester tester, String name) async {
  debugPrint('SHOW $name');
  final end = DateTime.now().add(_pause);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> waitUntil(
  WidgetTester tester,
  String what,
  bool Function() done,
) async {
  for (var i = 0; i < 100 && !done(); i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(done(), isTrue, reason: what);
  await tester.pump(const Duration(milliseconds: 500));
}
