import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iconsax/iconsax.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_phone.dart';
import '../../helpers/home_tabs_page.dart';
import '../../helpers/pump.dart';

void main() {
  testWidgets(
    'settings are saved when the user leaves during the check',
    (tester) => ignoringListTileInk(() async {
      final phone = FakePhone(tester);
      await phone.openApp(screen: allSettingsScreen);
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
      expect(
        find.text('Settings validated and saved successfully'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 5));
      await phone.settle();
      await tester.tap(find.byIcon(Iconsax.microphone));
      await phone.settle();
      expect(find.byIcon(Iconsax.stop_circle), findsOneWidget);
      expect(phone.micOn, isFalse);
      await phone.closeApp();
    }),
  );
}
