import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/settings/fake_key_checks.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  late KeyChecker keys;

  setUp(() => keys = KeyChecker());

  Widget screen() => SettingsScreen(searchService: keys.search);

  Future<void> enterKeysAndSave(WidgetTester tester, String brave) async {
    await tester.enterText(braveKeyField, brave);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & Validate'));
    await tester.pumpAndSettle();
  }

  testWidgets('checks the key and saves it when it works', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester, screen: screen());
    await enterKeysAndSave(tester, ' BSA-good ');

    expect(keys.braveChecked, ['BSA-good'], reason: 'without the spaces');
    expect(snackBarTexts(tester), [
      'Settings validated and saved successfully',
    ]);
    expect(find.text('You have unsaved changes'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('braveApiKey'), 'BSA-good');
    expect(prefs.getString('searchProvider'), 'brave');
  });

  testWidgets('keeps a rejected Brave key unsaved and says so', (tester) async {
    SharedPreferences.setMockInitialValues({});
    keys.goodBraveKey = 'something else';
    await pumpSettings(tester, screen: screen());
    await enterKeysAndSave(tester, 'BSA-expired');

    expect(keys.braveChecked, ['BSA-expired']);
    expect(snackBarTexts(tester), ['One or more API keys are invalid']);
    expect(find.text('You have unsaved changes'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('braveApiKey'), isNull);
  });

  testWidgets('reports a key check that fails to run', (tester) async {
    SharedPreferences.setMockInitialValues({});
    keys.braveError = Exception('offline');
    await pumpSettings(tester, screen: screen());
    await enterKeysAndSave(tester, 'BSA-good');

    expect(snackBarTexts(tester).single, contains('offline'));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('braveApiKey'), isNull);
  });
}
