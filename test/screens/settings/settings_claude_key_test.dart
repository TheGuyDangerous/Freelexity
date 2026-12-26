import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/widgets/settings/sections/speech_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/fake_claude.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('saves without a Groq key when Claude is chosen', (tester) async {
    saveClaudeKey();
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
    });
    await pumpSettings(tester);
    expect(find.text('Claude API key or access token'), findsOneWidget);
    await enableGoogleAndSave(tester);

    expect(snackBarTexts(tester), [
      'Settings validated and saved successfully',
    ]);
  });

  testWidgets('offers Whisper only with a Groq key', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester);

    expect(find.byType(SpeechSection), findsNothing);

    await tester.enterText(find.byKey(const Key('groq-key')), 'gsk');
    await tester.pump();
    expect(find.byType(SpeechSection), findsOneWidget);
  });
}
