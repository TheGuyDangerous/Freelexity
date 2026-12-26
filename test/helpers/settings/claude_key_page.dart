import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/settings/claude/claude_key_card.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../llm/fake_claude.dart';

Future<void> pumpClaudeKeyCard(
  WidgetTester tester,
  FakeClaude claude, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    localizedApp(
      locale: locale,
      home: Scaffold(body: ClaudeKeyCard(api: claude.api)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> checkClaudeKey(WidgetTester tester, String key) async {
  await tester.enterText(find.byType(TextField), key);
  await tester.pump();
  await tester.tap(find.text('Check key'));
  await tester.pumpAndSettle();
}
