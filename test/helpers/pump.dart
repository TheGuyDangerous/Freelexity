import 'package:flutter/foundation.dart';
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
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(condition(), isTrue, reason: reason);
}

/// Runs [body] while ignoring the "ListTile ink may be invisible" debug
/// report that the existing settings rows (ListTiles in coloured
/// Containers) raise; it is cosmetic and predates these tests.
Future<void> ignoringListTileInk(Future<void> Function() body) async {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains(
      'ListTile background color or ink splashes may be invisible',
    )) {
      return;
    }
    original?.call(details);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = original;
  }
}
