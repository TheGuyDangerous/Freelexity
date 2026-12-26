import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/assistant/assistant_settings_page.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  late AssistantSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = AssistantSettingsPage();
  });

  testWidgets('picks a system voice of the app language and a speed', (
    tester,
  ) async {
    await page.show(tester);

    await tester.tap(find.byKey(const Key('assistant-voice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('en-x-two (en)').last);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('assistant-speech-rate')),
      const Offset(500, 0),
    );
    await tester.pumpAndSettle();

    var settings = await savedAssistantSettings();
    expect(page.voices.asked, ['en']);
    expect(settings.voiceName, 'en-x-two');
    expect(settings.voiceLocale, 'en');
    expect(settings.speechRate, AssistantSettings.maxSpeechRate);

    await tester.tap(find.byKey(const Key('assistant-voice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default voice').last);
    await tester.pumpAndSettle();

    settings = await savedAssistantSettings();
    expect(settings.voiceName, isNull);
  });

  for (final locale in translatedLocales) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final strings = stringsFor(locale.languageCode);
      await page.show(tester, locale: locale);

      expect(find.text(strings.assistantSettingsTitle), findsOneWidget);
      expect(find.text(strings.assistantSettingsListenOnOpen), findsOneWidget);
      expect(page.voices.asked, [locale.languageCode]);
      expect(tester.takeException(), isNull);
    });
  }
}
