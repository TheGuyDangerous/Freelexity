import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/fake_claude.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('shows the Claude key and saves the settings', (tester) async {
    saveClaudeKey();
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
    });
    await pumpSettings(tester);
    expect(find.text('Claude API key or access token'), findsOneWidget);
    await changeAndSave(tester);

    expect(snackBarTexts(tester), ['Settings saved']);
    expect(find.text('You have unsaved changes'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('incognitoMode'), isTrue);
  });
}
