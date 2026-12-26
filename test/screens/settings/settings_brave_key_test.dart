import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/settings/fake_key_checks.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  late KeyChecker keys;

  setUp(() => keys = KeyChecker());

  Widget screen() =>
      SettingsScreen(searchService: keys.search, groqApiService: keys.groq);

  Future<void> enterKeysAndSave(
    WidgetTester tester,
    String brave,
    String groq,
  ) async {
    await tester.enterText(braveKeyField, brave);
    await tester.enterText(
      find.widgetWithText(TextField, 'Groq API Key'),
      groq,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & Validate'));
    await tester.pumpAndSettle();
  }

  testWidgets('checks both keys and saves them when they work', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester, screen: screen());
    await enterKeysAndSave(tester, ' BSA-good ', 'gsk_good');

    expect(keys.braveChecked, ['BSA-good'], reason: 'without the spaces');
    expect(keys.groqChecked, ['gsk_good']);
    expect(snackBarTexts(tester), [
      'Settings validated and saved successfully',
    ]);
    expect(find.text('You have unsaved changes'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('braveApiKey'), 'BSA-good');
    expect(prefs.getString('groqApiKey'), 'gsk_good');
    expect(prefs.getString('searchProvider'), 'brave');
  });

  testWidgets('keeps a rejected Brave key unsaved and says so', (tester) async {
    SharedPreferences.setMockInitialValues({});
    keys.goodBraveKey = 'something else';
    await pumpSettings(tester, screen: screen());
    await enterKeysAndSave(tester, 'BSA-expired', 'gsk_good');

    expect(keys.braveChecked, ['BSA-expired']);
    expect(snackBarTexts(tester), ['One or more API keys are invalid']);
    expect(find.text('You have unsaved changes'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('braveApiKey'), isNull);
  });

  testWidgets('needs the Brave key even with a local summarizer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    keys.goodBraveKey = 'something else';
    await pumpSettings(tester, screen: screen());
    await enterKeysAndSave(tester, 'BSA-expired', '');

    expect(keys.groqChecked, isEmpty, reason: 'no Groq key to check');
    expect(snackBarTexts(tester), ['One or more API keys are invalid']);
  });

  testWidgets('reports a key check that fails to run', (tester) async {
    SharedPreferences.setMockInitialValues({});
    keys.braveError = Exception('offline');
    await pumpSettings(tester, screen: screen());
    await enterKeysAndSave(tester, 'BSA-good', 'gsk_good');

    expect(snackBarTexts(tester).single, contains('offline'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('braveApiKey'), isNull);
  });
}
