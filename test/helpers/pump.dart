import 'package:flutter_test/flutter_test.dart';

/// Pumps until [condition] holds, letting real file I/O finish in between.
///
/// Widget tests run in fake time, so work that waits on the file system
/// only completes when real time is allowed to pass with `runAsync`.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() condition, {
  String reason = 'condition was never met',
}) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump();
  }
  expect(condition(), isTrue, reason: reason);
}
