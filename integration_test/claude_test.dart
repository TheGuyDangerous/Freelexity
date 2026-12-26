import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/services/llm/claude/claude_key_store.dart';
import 'package:freelexity/widgets/model_picker/model_button.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/helpers/llm/fake_claude.dart';
import 'helpers/claude_search.dart';
import 'helpers/simulator.dart';
import 'helpers/slow_claude.dart';

void main() => http.runWithClient(_walkThrough, () => slowClaude);

void _walkThrough() {
  prepareSimulator();

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await settle(tester);
  }

  Future<void> checkKey(WidgetTester tester, String key) async {
    final field = tester.widget<TextField>(find.byType(TextField).first);
    field.controller!.text = key;
    await settle(tester);
    await tapText(tester, 'Check key');
  }

  Future<void> useClaude(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'first_launch': false,
      'enableImageSearch': false,
    });
    await const ClaudeKeyStore().remove();
    app.main();
    final button = find.byType(ModelButton);
    for (var i = 0; i < 100 && button.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settle(tester);
    await show(tester, '1-home-without-a-model');
    await tapText(tester, 'Choose a model');
    await show(tester, '2-nothing-set-up');
    await tester.tap(find.byKey(const Key('set-up-claude')));
    await settle(tester);

    await checkKey(tester, 'sk-ant-ort01-test');
    await show(tester, '3-refresh-token-rejected');
    await checkKey(tester, testClaudeKey);
    await show(tester, '4-key-saved');
    expect(await const ClaudeKeyStore().read(), testClaudeKey);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await show(tester, '5-models');
    await tapText(tester, 'Sonnet 5.5');
    expect(find.text('Sonnet 5.5'), findsOneWidget);
    await tester.tap(find.byType(TextField));
    await settle(tester);
    await show(tester, '6-keyboard');

    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    final search = ClaudeSearch();
    final page = MaterialPageRoute<void>(
      builder: (_) =>
          ThreadLoadingScreen(query: 'jaguar', searchService: search),
    );
    unawaited(navigator.push(page));
    await settle(tester);
    expect(find.text('Written by Sonnet 5.5'), findsOneWidget);
    await show(tester, '7-being-written');
    for (var i = 0; i < 8; i++) {
      await settle(tester);
    }
    expect(find.textContaining('for its size.'), findsOneWidget);
    await show(tester, '8-answer');
    await const ClaudeKeyStore().remove();
  }

  testWidgets(
    'adds a key, picks a model and gets an answer from Claude',
    useClaude,
  );
}
