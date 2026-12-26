import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_phone.dart';
import '../../helpers/home_tabs_page.dart';
import '../../helpers/pump.dart';

void main() {
  testWidgets(
    'typed API keys and questions are still there',
    (tester) => ignoringListTileInk(() async {
      final phone = FakePhone(tester);
      await phone.openApp(screen: allSettingsScreen);
      await tester.enterText(find.byType(TextField), 'half a quest');
      await openTab(phone, 'Settings');
      await tester.enterText(groqKey, 'gsk_new');
      await tester.pump();

      await openTab(phone, 'Search');
      expect(find.text('half a quest'), findsOneWidget);

      await openTab(phone, 'Settings');
      expect(find.text('gsk_new'), findsOneWidget);
      expect(find.text('Save & Validate'), findsOneWidget);
      await phone.closeApp();
    }),
  );

  testWidgets('the library shows the latest searches every time', (
    tester,
  ) async {
    final phone = FakePhone(
      tester,
      settings: {LlmSettingsStore.providerKey: 'onDevice'},
    );
    await phone.openApp(screen: allSettingsScreen);
    await openTab(phone, 'Library');
    expect(find.text('volcano'), findsNothing);
    await openTab(phone, 'Search');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('search_history', [
      '{"query":"volcano","timestamp":"2026-01-01T10:00:00"}',
    ]);
    await openTab(phone, 'Library');

    expect(find.text('volcano'), findsOneWidget);
    await phone.closeApp();
  });
}
