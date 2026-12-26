import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/settings/fake_key_checks.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('saves without a Groq key when a local provider is chosen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    await pumpSettings(tester);
    await changeAndSave(tester);

    expect(snackBarTexts(tester), [
      'Settings validated and saved successfully',
    ]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('incognitoMode'), isTrue);
  });

  testWidgets('still requires a Groq key for the Groq provider', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester);
    await changeAndSave(tester);

    expect(snackBarTexts(tester), ['Groq API key is invalid']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('incognitoMode'), isNull);
  });

  testWidgets('saves a copied key without the spaces around it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final groq = GroqKeyCheck();
    await pumpSettings(tester, screen: SettingsScreen(groqApiService: groq));
    await tester.enterText(
      find.widgetWithText(TextField, 'Groq API Key'),
      ' gsk_good ',
    );
    await changeAndSave(tester);

    expect(groq.checked, ['gsk_good']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('groqApiKey'), 'gsk_good');
    expect(find.text('You have unsaved changes'), findsNothing);
  });

  testWidgets('reports a key check that fails to run', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final groq = GroqKeyCheck()..error = Exception('offline');
    await pumpSettings(tester, screen: SettingsScreen(groqApiService: groq));
    await tester.enterText(
      find.widgetWithText(TextField, 'Groq API Key'),
      'gsk_good',
    );
    await changeAndSave(tester);

    expect(snackBarTexts(tester).single, contains('offline'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('groqApiKey'), isNull);
  });
}
