import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';

import 'helpers/llm/fake_claude.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    L10n.current = L10n.fallback;
    forgetClaudeKey();
  });
  await testMain();
}
