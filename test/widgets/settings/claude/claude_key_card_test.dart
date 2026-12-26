import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_key_store.dart';
import 'package:freelexity/services/llm/claude/claude_models.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/fake_claude.dart';
import '../../../helpers/settings/claude_key_page.dart';

void main() {
  late FakeClaude claude;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    forgetClaudeKey();
    claude = FakeClaude();
  });

  Future<SummarizationProviderType> provider() async =>
      (await LlmSettingsStore().load()).provider;

  testWidgets('checks a key, keeps it and starts using Claude', (tester) async {
    await pumpClaudeKeyCard(tester, claude);
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );

    await checkClaudeKey(tester, ' $testClaudeKey ');

    expect(claude.requests.single.url.path, '/v1/models');
    expect(await const ClaudeKeyStore().read(), testClaudeKey);
    expect(await provider(), SummarizationProviderType.claude);
    expect(await const ClaudeModels().load(), ClaudeModels.builtIn);
    expect(find.text('This key works. Claude is ready.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getKeys().map(prefs.get).join();
    expect(stored, isNot(contains('sk-ant')));
  });

  testWidgets('a working model stays chosen', (tester) async {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'gsk'});
    await pumpClaudeKeyCard(tester, claude);
    await checkClaudeKey(tester, testClaudeKey);

    expect(await provider(), SummarizationProviderType.groq);
  });

  for (final token in ['sk-ant-oat01-abc', 'sk-ant-ort01-abc']) {
    testWidgets('does not take ${token.substring(0, 10)}', (tester) async {
      await pumpClaudeKeyCard(tester, claude);
      await checkClaudeKey(tester, token);

      expect(find.textContaining("Anthropic's own apps"), findsOneWidget);
      expect(find.text('Get a key'), findsOneWidget);
      expect(claude.requests, isEmpty);
      expect(await const ClaudeKeyStore().read(), isEmpty);

      await checkClaudeKey(tester, testClaudeKey);
      expect(find.textContaining("Anthropic's own apps"), findsNothing);
      expect(await const ClaudeKeyStore().read(), testClaudeKey);
    });
  }

  testWidgets('says what a key looks like', (tester) async {
    await pumpClaudeKeyCard(tester, claude);
    await checkClaudeKey(tester, 'gsk_other');

    expect(find.textContaining('start with sk-ant-api'), findsOneWidget);
    expect(claude.requests, isEmpty);
  });

  testWidgets('a refused key is not saved', (tester) async {
    claude
      ..status = 401
      ..body = claudeError('authentication_error');
    await pumpClaudeKeyCard(tester, claude);
    await checkClaudeKey(tester, testClaudeKey);

    expect(find.textContaining('did not accept'), findsOneWidget);
    expect(await const ClaudeKeyStore().read(), isEmpty);
  });

  testWidgets('a saved key can be checked and removed', (tester) async {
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
