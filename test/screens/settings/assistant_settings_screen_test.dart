import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/settings/assistant_settings_screen.dart';
import 'package:freelexity/services/voice_assistant/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/assistant_setup.dart';
import 'package:freelexity/services/voice_assistant/system_voices.dart';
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

  Future<void> showScreen(WidgetTester tester,
      {Locale locale = const Locale('en')}) async {
    // A 360 dp wide phone, tall enough to show the whole page.
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(localizedApp(
      locale: locale,
      home: AssistantSettingsScreen(setup: setup, voices: voices),
    ));
    await tester.pumpAndSettle();
  }

  Future<AssistantSettings> saved() => const AssistantSettingsStore().load();

  testWidgets('explains the assistant and how to make it the default',
      (tester) async {
    await showScreen(tester);

    expect(find.text('Voice assistant'), findsOneWidget);
    expect(find.textContaining('can be your phone\'s digital assistant'),
        findsOneWidget);
    expect(find.text('Freelexity is not your digital assistant yet.'),
        findsOneWidget);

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

  testWidgets('checks again after coming back from Android settings',
      (tester) async {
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

  testWidgets('points to the settings app when Android cannot open them',
      (tester) async {
    setup.opens = false;
    await showScreen(tester);

    await tester.tap(find.byKey(const Key('assistant-open-system-settings')));
    await tester.pump();

    expect(find.textContaining('Default apps > Digital assistant app'),
        findsOneWidget);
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

  testWidgets('picks a system voice of the app language and a speed',
      (tester) async {
    await showScreen(tester);

    await tester.tap(find.byKey(const Key('assistant-voice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('en-x-two (en)').last);
    await tester.pumpAndSettle();
    await tester.drag(
        find.byKey(const Key('assistant-speech-rate')), const Offset(500, 0));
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

  testWidgets('shows what was saved before', (tester) async {
    await const AssistantSettingsStore().save(const AssistantSettings(
      listenOnOpen: false,
      circleSize: AssistantCircleSize.small,
    ));
    await showScreen(tester);

    expect(
        tester
            .widget<SwitchListTile>(
                find.byKey(const Key('assistant-listen-on-open')))
            .value,
        isFalse);
    expect(
        tester
            .widget<SegmentedButton<AssistantCircleSize>>(
                find.byKey(const Key('assistant-circle-size')))
            .selected,
        {AssistantCircleSize.small});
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
