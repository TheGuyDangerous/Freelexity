import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_key_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/fake_claude.dart';
import '../../../helpers/settings/claude_key_page.dart';

void main() {
  testWidgets('a saved key can be checked and removed', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final claude = FakeClaude();
    saveClaudeKey();
    await pumpClaudeKeyCard(tester, claude);
    expect(find.textContaining(testClaudeKey), findsNothing);
    await tester.tap(find.text('Check key'));
    await tester.pumpAndSettle();
    expect(claude.requests.single.headers['x-api-key'], testClaudeKey);

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(await const ClaudeKeyStore().read(), isEmpty);
    expect(find.byType(TextField), findsOneWidget);
  });
}
