import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/assistant/assistant_settings_screen.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings_store.dart';
import 'package:freelexity/services/voice_assistant/speaking/eleven_labs_api.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'fake_assistant_phone.dart';

Future<AssistantSettings> savedAssistantSettings() =>
    const AssistantSettingsStore().load();

class AssistantSettingsPage {
  final FakeAssistantSetup setup = FakeAssistantSetup();
  final FakeSystemVoices voices = FakeSystemVoices();
  final List<http.Request> elevenLabsRequests = [];
  http.Response elevenLabsReply = http.Response(
    jsonEncode({
      'voices': [
        {'voice_id': 'v-rachel', 'name': 'Rachel'},
        {'voice_id': 'v-adam', 'name': 'Adam'},
      ],
    }),
    200,
  );

  Future<void> show(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      localizedApp(
        locale: locale,
        home: AssistantSettingsScreen(
          setup: setup,
          voices: voices,
          elevenLabs: _elevenLabs,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ElevenLabsApi _elevenLabs(String apiKey) => ElevenLabsApi(
    apiKey: apiKey,
    client: MockClient((request) async {
      elevenLabsRequests.add(request);
      return elevenLabsReply;
    }),
  );
}
