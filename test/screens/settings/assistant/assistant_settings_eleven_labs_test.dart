import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/assistant/assistant_settings_page.dart';
import '../../../helpers/l10n/l10n.dart';

import 'package:freelexity/services/voice_assistant/settings/assistant_choices.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings_store.dart';

void main() {
  late AssistantSettingsPage page;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    page = AssistantSettingsPage();
  });

  testWidgets('reads answers with an ElevenLabs voice of the account', (
    tester,
  ) async {
    await page.show(tester);
    expect(find.byKey(const Key('elevenlabs-key')), findsNothing);

    await tester.tap(find.text('ElevenLabs'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('elevenlabs-key')),
        matching: find.byType(TextField),
      ),
      ' sk_test ',
    );
    await tester.tap(find.byKey(const Key('elevenlabs-load')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('elevenlabs-voice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rachel').last);
    await tester.pumpAndSettle();

    expect(page.elevenLabsRequests.single.headers['xi-api-key'], 'sk_test');
    final settings = await savedAssistantSettings();
    expect(settings.voiceEngine, AssistantVoiceEngine.elevenLabs);
    expect(settings.elevenLabsApiKey, 'sk_test');
    expect(settings.elevenLabsVoiceId, 'v-rachel');
    expect(settings.elevenLabsVoiceName, 'Rachel');
    expect(settings.usesElevenLabs, isTrue);
  });

  testWidgets('says why the ElevenLabs voices could not be loaded', (
    tester,
  ) async {
    page.elevenLabsReply = http.Response('', 401);
    await const AssistantSettingsStore().save(
      const AssistantSettings(
        voiceEngine: AssistantVoiceEngine.elevenLabs,
        elevenLabsApiKey: 'sk_old',
      ),
    );
    await page.show(tester, locale: const Locale('es'));

    await tester.tap(find.byKey(const Key('elevenlabs-load')));
    await tester.pumpAndSettle();

    expect(find.text(stringsFor('es').elevenLabsKeyRejected), findsOneWidget);
  });
}
