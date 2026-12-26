// What the user typed in one tab survives a look at another one.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/widgets/settings/api_key_input.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_phone.dart';
import '../../helpers/pump.dart';

void main() {
  // High enough to see all the settings.
  const screen = Size(1000, 4000);

  Future<void> openTab(FakePhone phone, String name) async {
    await phone.tester.tap(find.descendant(
        of: find.byType(NavigationBar), matching: find.text(name)));
    await phone.settle();
  }

  final groqKey = find.descendant(
      of: find.widgetWithText(ApiKeyInput, 'Groq API Key'),
      matching: find.byType(TextField));

  testWidgets(
      'typed API keys and questions are still there',
      (tester) => ignoringListTileInk(() async {
            final phone = FakePhone(tester);
            await phone.openApp(screen: screen);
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
          }));

  testWidgets(
      'settings are saved when the user leaves during the check',
      (tester) => ignoringListTileInk(() async {
            final phone = FakePhone(tester);
            await phone.openApp(screen: screen);
            final groq = Completer<http.Response>();
            await http.runWithClient(() async {
              await openTab(phone, 'Settings');
              await tester.enterText(find.byType(TextField).first, '');
              await tester.enterText(groqKey, 'gsk_new');
              await tester.tap(find.text('Use OpenAI Whisper Model'));
              await tester.pump();
              await tester.tap(find.text('Save & Validate'));
              await tester.pump();
              await openTab(phone, 'Search');
              groq.complete(http.Response('{}', 200));
              await phone.settle();
            }, () => MockClient((_) => groq.future));

            final prefs = await SharedPreferences.getInstance();
            expect(prefs.getString('groqApiKey'), 'gsk_new');
            expect(find.text('Settings validated and saved successfully'),
                findsOneWidget);

            // The search tab was already open, but uses the new settings: Whisper
            // records, and the phone's recogniser stays off.
            await tester.pump(const Duration(seconds: 5));
            await phone.settle();
            await tester.tap(find.byIcon(Iconsax.microphone));
            await phone.settle();
            expect(find.byIcon(Iconsax.stop_circle), findsOneWidget);
            expect(phone.micOn, isFalse);
            await phone.closeApp();
          }));

  testWidgets('the library shows the latest searches every time',
      (tester) async {
    final phone =
        FakePhone(tester, settings: {LlmSettingsStore.providerKey: 'onDevice'});
    await phone.openApp(screen: screen);
    await openTab(phone, 'Library');
    expect(find.text('volcano'), findsNothing);
    await openTab(phone, 'Search');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('search_history',
        ['{"query":"volcano","timestamp":"2026-01-01T10:00:00"}']);
    await openTab(phone, 'Library');

    expect(find.text('volcano'), findsOneWidget);
    await phone.closeApp();
  });
}
