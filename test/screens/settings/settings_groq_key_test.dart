import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('saves without a Groq key when a local provider is chosen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    await pumpSettings(tester);
    await enableGoogleAndSave(tester);

    expect(snackBarTexts(tester), [
      'Settings validated and saved successfully',
    ]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('searchProvider'), 'google');
    expect(prefs.getBool('useGoogleSearch'), isTrue);
  });

  testWidgets('still requires a Groq key for the Groq provider', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await pumpSettings(tester);
    await enableGoogleAndSave(tester);

    expect(snackBarTexts(tester), ['Groq API key is invalid']);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('searchProvider'), isNull);
    expect(prefs.getBool('useGoogleSearch'), isNull);
  });

  testWidgets('saves a copied key without the spaces around it', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
    });
    await http.runWithClient(() async {
      await pumpSettings(tester);
      await tester.enterText(find.byType(TextField).last, ' gsk_copied ');
      await enableGoogleAndSave(tester);
    }, () => MockClient((_) async => http.Response('{}', 200)));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('groqApiKey'), 'gsk_copied');
  });
}
