import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // A widget test that pumps the app's delegates points L10n.current at its
  // language, so every test starts in English again.
  setUp(() => L10n.current = L10n.fallback);
  await testMain();
}
