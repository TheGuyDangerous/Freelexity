import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/fake_claude.dart';
import '../../helpers/settings/settings_page.dart';

void main() {
  testWidgets('writing the answer live can be turned off', (tester) async {
    saveClaudeKey();
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'claude',
    });
    await pumpSettings(tester);

    await tester.tap(find.text('Write the answer live'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & Validate'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('writeAnswerLive'), isFalse);
  });
}
