import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/liquid_glass.dart';

import '../helpers/app/plugin_mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    LiquidGlass.isAvailable = false;
  });

  for (final answer in [true, false]) {
    test('an iPhone that answers $answer', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final calls = mockChannel('freelexity/glass', (_) => answer);

      await LiquidGlass.load();

      expect(calls.single.method, 'isAvailable');
      expect(LiquidGlass.isAvailable, answer);
    });
  }

  test('Android is never asked', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final calls = mockChannel('freelexity/glass', (_) => true);

    await LiquidGlass.load();

    expect(calls, isEmpty);
    expect(LiquidGlass.isAvailable, isFalse);
  });
}
