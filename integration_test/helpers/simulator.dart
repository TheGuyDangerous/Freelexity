import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// ignore: use_named_constants
const _pause = Duration(seconds: int.fromEnvironment('PAUSE_SECONDS'));

void prepareSimulator() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (var i = 0; i < 100 && !binding.semanticsEnabled; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  });
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> show(WidgetTester tester, String name) async {
  debugPrint('SHOW $name');
  final end = DateTime.now().add(_pause);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
