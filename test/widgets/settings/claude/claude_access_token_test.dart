import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_exception.dart';
import 'package:freelexity/services/llm/claude/claude_key.dart';
import 'package:freelexity/services/llm/claude/claude_key_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/fake_claude.dart';
import '../../../helpers/settings/claude_key_page.dart';

void main() {
  const token = 'sk-ant-oat01-example_only';
  const store = ClaudeKeyStore();
  late FakeClaude claude;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    forgetClaudeKey();
    claude = FakeClaude();
  });

  if (!allowClaudeAccessToken) {
    testWidgets('a saved token can only be removed', (tester) async {
      saveClaudeKey(token);
      await pumpClaudeKeyCard(tester, claude);
      await expectLater(
        claude.api.ask(model: 'claude-sonnet-5-5', content: 'Hello'),
        throwsA(isA<ClaudeException>()),
      );
      expect(claude.requests, isEmpty);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(await store.read(), isEmpty);
    });
    return;
  }

  testWidgets('uses a checked bearer token until removal', (tester) async {
    await pumpClaudeKeyCard(tester, claude);
    await checkClaudeKey(tester, ' $token ');
    expect(await store.read(), token);
    expect(find.byType(TextField), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().map(prefs.get).join(), isNot(contains(token)));

    await claude.api.ask(model: 'claude-sonnet-5-5', content: 'Hello');
    expect(claude.requests.map((r) => r.url.path), [
      '/v1/models',
      '/v1/messages',
    ]);
    for (final request in claude.requests) {
      expect(request.headers['authorization'], 'Bearer $token');
      expect(request.headers['x-api-key'], isNull);
      expect(request.body, isNot(contains(token)));
      expect(request.url.toString(), isNot(contains(token)));
    }

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(await store.read(), isEmpty);
    await expectLater(
      claude.api.ask(model: 'claude-sonnet-5-5', content: 'Hello'),
      throwsA(isA<ClaudeException>()),
    );
    expect(claude.requests, hasLength(2));
  });

  testWidgets('a rejected token stays out of storage', (tester) async {
    claude
      ..status = 401
      ..body = claudeError('authentication_error');
    await pumpClaudeKeyCard(tester, claude);
    await checkClaudeKey(tester, token);
    expect(claude.requests, hasLength(1));
    expect(await store.read(), isEmpty);
  });
}
