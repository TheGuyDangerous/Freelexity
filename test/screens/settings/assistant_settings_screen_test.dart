import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/assistant_settings_screen.dart';
import 'package:freelexity/services/voice_assistant/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/assistant_setup.dart';
import 'package:freelexity/services/voice_assistant/elevenlabs_speech_output.dart';
import 'package:freelexity/services/voice_assistant/system_voices.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n.dart';

class _FakeSetup implements AssistantSetup {
  bool? isDefault = false;
  bool opens = true;
  int opened = 0;

  @override
  Future<bool?> isDefaultAssistant() async => isDefault;

  @override
  Future<bool> openSystemSettings() async {
    opened++;
    return opens;
  }
}

class _FakeVoices implements SystemVoices {
  final List<String> asked = [];

  @override
  Future<List<SystemVoice>> forLanguage(String languageCode) async {
    asked.add(languageCode);
    return [
      SystemVoice(name: '$languageCode-x-one', locale: languageCode),
      SystemVoice(name: '$languageCode-x-two', locale: languageCode),
    ];
  }
}

void main() {
  late _FakeSetup setup;
  late _FakeVoices voices;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = _FakeSetup();
    voices = _FakeVoices();
  });

  /// What the fake ElevenLabs account answers for its voices.
  late http.Response elevenLabsVoices;
  late List<http.Request> elevenLabsRequests;

  setUp(() {
    elevenLabsVoices = http.Response(
      jsonEncode({
        'voices': [
          {'voice_id': 'v-rachel', 'name': 'Rachel'},
          {'voice_id': 'v-adam', 'name': 'Adam'},
        ],
      }),
      200,
    );
    elevenLabsRequests = [];
  });

  Future<void> showScreen(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    // A 360 dp wide phone, tall enough to show the whole page.
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      localizedApp(
        locale: locale,
        home: AssistantSettingsScreen(
          setup: setup,
          voices: voices,
          elevenLabs: (key) => ElevenLabsApi(
            apiKey: key,
            client: MockClient((request) async {
              elevenLabsRequests.add(request);
              return elevenLabsVoices;
            }),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<AssistantSettings> saved() => const AssistantSettingsStore().load();

  testWidgets('explains the assistant and how to make it the default', (
    tester,
  ) async {
    await showScreen(tester);

    expect(find.text('Voice assistant'), findsOneWidget);
    expect(
      find.textContaining('can be your phone\'s digital assistant'),
      findsOneWidget,
    );
    expect(
      find.text('Freelexity is not your digital assistant yet.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Set as digital assistant'));
    await tester.pump();

    expect(setup.opened, 1);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('says when Freelexity already is the assistant', (tester) async {
    setup.isDefault = true;
    await showScreen(tester);

    expect(find.text('Freelexity is your digital assistant.'), findsOneWidget);
    expect(find.text('Open Android settings'), findsOneWidget);
  });

  testWidgets('checks again after coming back from Android settings', (
    tester,
  ) async {
    await showScreen(tester);
    setup.isDefault = true;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Freelexity is your digital assistant.'), findsOneWidget);
  });

  testWidgets('points to the settings app when Android cannot open them', (
    tester,
  ) async {
    setup.opens = false;
    await showScreen(tester);

    await tester.tap(find.byKey(const Key('assistant-open-system-settings')));
    await tester.pump();

    expect(
      find.textContaining('Default apps > Digital assistant app'),
      findsOneWidget,
    );
  });

  testWidgets('saves every choice straight away', (tester) async {
    await showScreen(tester);

    await tester.tap(find.text('Listen right away'));
    await tester.tap(find.text('Haptic feedback'));
    await tester.tap(find.text('Large'));
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();

    final settings = await saved();
    expect(settings.listenOnOpen, isFalse);
    expect(settings.hapticFeedback, isFalse);
    expect(settings.circleSize, AssistantCircleSize.large);
    expect(settings.animation, AssistantAnimation.off);
  });

  testWidgets('picks a system voice of the app language and a speed', (
    tester,
  ) async {
    await showScreen(tester);

    await tester.tap(find.byKey(const Key('assistant-voice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('en-x-two (en)').last);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('assistant-speech-rate')),
      const Offset(500, 0),
    );
    await tester.pumpAndSettle();

    var settings = await saved();
    expect(voices.asked, ['en']);
    expect(settings.voiceName, 'en-x-two');
    expect(settings.voiceLocale, 'en');
    expect(settings.speechRate, AssistantSettings.maxSpeechRate);

    await tester.tap(find.byKey(const Key('assistant-voice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Default voice').last);
    await tester.pumpAndSettle();

    settings = await saved();
    expect(settings.voiceName, isNull);
  });

  testWidgets('reads answers with an ElevenLabs voice of the account', (
    tester,
  ) async {
    await showScreen(tester);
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

    expect(elevenLabsRequests.single.headers['xi-api-key'], 'sk_test');
    final settings = await saved();
    expect(settings.voiceEngine, AssistantVoiceEngine.elevenLabs);
    expect(settings.elevenLabsApiKey, 'sk_test');
    expect(settings.elevenLabsVoiceId, 'v-rachel');
    expect(settings.elevenLabsVoiceName, 'Rachel');
    expect(settings.usesElevenLabs, isTrue);
  });

  testWidgets('says why the ElevenLabs voices could not be loaded', (
    tester,
  ) async {
    elevenLabsVoices = http.Response('', 401);
    await const AssistantSettingsStore().save(
      const AssistantSettings(
        voiceEngine: AssistantVoiceEngine.elevenLabs,
        elevenLabsApiKey: 'sk_old',
      ),
    );
    await showScreen(tester, locale: const Locale('es'));

    await tester.tap(find.byKey(const Key('elevenlabs-load')));
    await tester.pumpAndSettle();

    expect(find.text(stringsFor('es').elevenLabsKeyRejected), findsOneWidget);
  });

  testWidgets('puts a moved circle back at the bottom', (tester) async {
    await const AssistantSettingsStore().savePosition(-0.5);
    await showScreen(tester);

    await tester.tap(find.byKey(const Key('assistant-position-reset')));
    await tester.pumpAndSettle();

    expect((await saved()).position, AssistantSettings.bottom);
    expect(find.byKey(const Key('assistant-position-reset')), findsNothing);
  });

  testWidgets(
    'keeps where the overlay left the circle while the page is open',
    (tester) async {
      await showScreen(tester);
      await const AssistantSettingsStore().savePosition(-0.5);

      await tester.tap(find.byKey(const Key('assistant-haptics')));
      await tester.pumpAndSettle();

      final settings = await saved();
      expect(settings.hapticFeedback, isFalse);
      expect(settings.position, -0.5);
    },
  );

  testWidgets('shows what was saved before', (tester) async {
    await const AssistantSettingsStore().save(
      const AssistantSettings(
        listenOnOpen: false,
        circleSize: AssistantCircleSize.small,
      ),
    );
    await showScreen(tester);

    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const Key('assistant-listen-on-open')),
          )
          .value,
      isFalse,
    );
    expect(
      tester
          .widget<SegmentedButton<AssistantCircleSize>>(
            find.byKey(const Key('assistant-circle-size')),
          )
          .selected,
      {AssistantCircleSize.small},
    );
  });

  for (final locale in translatedLocales) {
    testWidgets('fits a phone in ${locale.languageCode}', (tester) async {
      final strings = stringsFor(locale.languageCode);
      await showScreen(tester, locale: locale);

      expect(find.text(strings.assistantSettingsTitle), findsOneWidget);
      expect(find.text(strings.assistantSettingsListenOnOpen), findsOneWidget);
      expect(voices.asked, [locale.languageCode]);
      expect(tester.takeException(), isNull);
    });
  }
}
