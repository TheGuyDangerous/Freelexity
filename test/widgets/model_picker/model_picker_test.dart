import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/services/llm/claude/claude_models.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/widgets/model_picker/model_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/fake_claude.dart';
import '../../helpers/llm/model_picker_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('before anything is set up it leads to the settings', (
    tester,
  ) async {
    await pumpModelButton(tester);
    expect(find.text('Choose a model'), findsOneWidget);
    await openModelSheet(tester);

    expect(find.text('Add key'), findsNWidgets(2));
    expect(find.text('Set up'), findsNWidgets(2));
    expect(find.byKey(const Key('model-claude-opus-5-5')), findsNothing);

    await tester.tap(find.byKey(const Key('set-up-claude')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('shows and remembers the chosen model', (tester) async {
    saveClaudeKey();
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
    });
    await pumpModelButton(tester);
    expect(find.text('Opus 5.5'), findsOneWidget);
    await openModelSheet(tester);
    expect(find.text('The fastest and cheapest'), findsOneWidget);
    await chooseModel(tester, 'claude-haiku-5-5');

    expect(find.byType(ModelSheet), findsNothing);
    expect(find.text('Haiku 5.5'), findsOneWidget);
    expect((await LlmSettingsStore().load()).claudeModel, 'claude-haiku-5-5');
  });

  testWidgets('switches to Groq when that has a key', (tester) async {
    saveClaudeKey();
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
      'groqApiKey': 'gsk',
    });
    await pumpModelButton(tester);
    await openModelSheet(tester);
    expect(find.text('Add key'), findsNothing);
    await chooseModel(tester, 'llama-3.3-70b-versatile');

    expect(find.text('Llama 3.3 70B'), findsOneWidget);
  });

  testWidgets('keeps older Claude models out of the way', (tester) async {
    saveClaudeKey();
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
      ClaudeModels.prefsKey: [
        'claude-opus-5-6',
        'claude-opus-5-5',
        'claude-opus-4-8',
      ],
    });
    await pumpModelButton(tester);
    await openModelSheet(tester);

    expect(find.text('Opus 5.6'), findsOneWidget);
    expect(find.byKey(const Key('model-claude-opus-5-5')), findsOneWidget);
    expect(find.text('Opus 4.8'), findsNothing);
    await tester.tap(find.text('More Claude models'));
    await tester.pumpAndSettle();
    expect(find.text('Opus 4.8'), findsOneWidget);
  });
}
