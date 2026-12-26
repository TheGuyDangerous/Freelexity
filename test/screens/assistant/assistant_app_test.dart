import 'dart:async';

import 'package:freelexity/screens/assistant/assistant_speech_output.dart';
import 'package:freelexity/services/voice_assistant/fallback_speech_output.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:freelexity/main.dart' as app;
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/assistant_app.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:freelexity/screens/assistant/voice_assistant_controller.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/assistant_handoff.dart';
import 'package:freelexity/services/voice_assistant/assistant_platform_bridge.dart';
import 'package:freelexity/services/voice_assistant/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/elevenlabs_speech_output.dart';
import 'package:freelexity/services/voice_assistant/tts_speech_output.dart';
import 'package:freelexity/services/voice_assistant/speech_input.dart';
import 'package:freelexity/theme/theme_provider.dart';
import 'package:freelexity/widgets/assistant/voice_circle.dart';
import 'package:freelexity/utils/assistant_launch.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/voice_assistant_fakes.dart';

void main() {
  const channel = MethodChannel(AssistantPlatformBridge.channelName);
  late FakeSpeechInput input;
  late FakeAnswerEngine engine;
  late FakeSpeechOutput output;
  late VoiceAssistantController controller;
  late List<String> platformCalls;
  late List<String> openedUrls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    input = FakeSpeechInput();
    engine = FakeAnswerEngine();
    output = FakeSpeechOutput();
    controller = VoiceAssistantController(
      speechInput: input,
      answerEngine: engine,
      speechOutput: output,
    );
    platformCalls = [];
    openedUrls = [];
  });

  tearDown(() => output.finish());

  Future<void> showApp(
    WidgetTester tester,
    AssistantLaunch launch, {
    Locale? locale,
    AssistantSettings settings = const AssistantSettings(),
    bool appOpens = true,
  }) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          platformCalls.add(call.method);
          if (!appOpens && call.method == 'openApp') {
            throw MissingPluginException();
          }
          return null;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider(locale)),
        ],
        child: AssistantApp(
          launch: launch,
          settings: settings,
          controller: controller,
          bridge: AssistantPlatformBridge(),
          openUrl: (url) async => openedUrls.add(url),
          threadBuilder: (answer) =>
              Scaffold(body: Text('Thread: ${answer.query}')),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> relaunch(WidgetTester tester, String route) async {
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          AssistantPlatformBridge.channelName,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('relaunch', route),
          ),
          (_) {},
        );
    await tester.pump();
    await tester.pump();
  }

  Future<void> getAnswer(WidgetTester tester) async {
    input.finalWords = 'capital of France';
    unawaited(controller.finishListening());
    await tester.pump();
    await tester.pump();
  }

  const assist = AssistantLaunch(trigger: AssistantTrigger.assist);

  testWidgets('the assist gesture opens the overlay listening', (tester) async {
    await showApp(tester, assist);

    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(controller.status, VoiceAssistantStatus.listening);
  });

  testWidgets('a keyboard preference waits for a tap', (tester) async {
    await showApp(
      tester,
      const AssistantLaunch(
        trigger: AssistantTrigger.assist,
        autoListen: false,
      ),
    );

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(input.startCalls, 0);
  });

  testWidgets('waits for a tap when Settings say so', (tester) async {
    await showApp(
      tester,
      assist,
      settings: const AssistantSettings(listenOnOpen: false),
    );

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(input.startCalls, 0);

    await tester.tap(find.byType(VoiceCircle));
    await tester.pump();
    expect(controller.status, VoiceAssistantStatus.listening);
  });

  test('reads with ElevenLabs only when it is fully set up', () {
    expect(speechOutputFor(const AssistantSettings()), isA<TtsSpeechOutput>());
    expect(
      speechOutputFor(
        const AssistantSettings(
          voiceEngine: AssistantVoiceEngine.elevenLabs,
          elevenLabsApiKey: 'sk_test',
        ),
      ),
      isA<TtsSpeechOutput>(),
      reason: 'no voice picked yet',
    );

    final eleven = speechOutputFor(
      const AssistantSettings(
        voiceEngine: AssistantVoiceEngine.elevenLabs,
        elevenLabsApiKey: 'sk_test',
        elevenLabsVoiceId: 'voice-1',
      ),
    );
    expect(eleven, isA<FallbackSpeechOutput>());
    eleven as FallbackSpeechOutput;
    expect(eleven.primary, isA<ElevenLabsSpeechOutput>());
    expect(eleven.fallback, isA<TtsSpeechOutput>());
  });

  testWidgets('remembers where the circle was dragged', (tester) async {
    await showApp(tester, assist);

    await tester.drag(
      find.byKey(const ValueKey('assistant-drag')),
      const Offset(0, -150),
    );
    await tester.pump();

    final position = await const AssistantSettingsStore().load();
    expect(position.position, lessThan(AssistantSettings.bottom));
  });

  testWidgets('closing the overlay finishes the activity', (tester) async {
    await showApp(tester, assist);

    await tester.tap(find.byKey(const ValueKey('assistant-close')));
    await tester.pump();

    expect(platformCalls, ['finish']);
    expect(input.cancelCalls, 1);
  });

  testWidgets('"Open in app" hands the answer to the app', (tester) async {
    await showApp(tester, assist);
    await getAnswer(tester);

    await tester.tap(find.text('Open in app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(platformCalls, contains('openApp'));
    expect(output.stopCalls, 1, reason: 'the voice stops');
    expect(
      find.text('Thread: capital of France'),
      findsNothing,
      reason: 'the thread opens in the app, not in the overlay',
    );
    final handed = await const AssistantHandoff().take();
    expect(handed!.query, 'capital of France');
    expect(handed.summary, '**Paris** is the capital of France.');
    expect(handed.sources.single.url, 'https://en.wikipedia.org/wiki/Paris');
  });

  testWidgets('"Open in app" shows the thread in the overlay without an app', (
    tester,
  ) async {
    await showApp(tester, assist, appOpens: false);
    await getAnswer(tester);

    await tester.tap(find.text('Open in app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Thread: capital of France'), findsOneWidget);
    expect(
      await const AssistantHandoff().take(),
      isNull,
      reason: 'nothing is left waiting for the app',
    );
  });

  testWidgets('another assist gesture goes back to the circle and listens', (
    tester,
  ) async {
    await showApp(tester, assist, appOpens: false);
    await getAnswer(tester);
    await tester.tap(find.text('Open in app'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    await relaunch(tester, '/assistant?source=assist');
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Thread: capital of France'), findsNothing);
    expect(find.byType(AssistantScreen), findsOneWidget);
    expect(controller.status, VoiceAssistantStatus.listening);
    expect(input.startCalls, 2);
  });

  testWidgets('a source chip opens the link', (tester) async {
    await showApp(tester, assist);
    await getAnswer(tester);

    await tester.tap(find.byKey(const ValueKey('assistant-source-0')));
    await tester.pump();

    expect(openedUrls, ['https://en.wikipedia.org/wiki/Paris']);
  });

  testWidgets('a denied mic opens the app settings', (tester) async {
    input.readiness = SpeechReadiness.permissionDenied;
    await showApp(tester, assist);

    await tester.tap(find.text('Open settings'));
    await tester.pump();

    expect(platformCalls, ['openAppSettings']);
  });

  testWidgets('missing keys open the app', (tester) async {
    engine.searchError = const AnswerEngineNotConfiguredException(
      'Add your keys.',
    );
    await showApp(tester, assist);
    await getAnswer(tester);

    await tester.tap(find.text('Open Freelexity'));
    await tester.pump();

    expect(platformCalls, ['openApp']);
  });

  testWidgets('closing the app releases the controller', (tester) async {
    await showApp(tester, assist);

    await tester.pumpWidget(const SizedBox());

    expect(input.cancelCalls, 1);
    expect(
      () => controller.addListener(() {}),
      throwsFlutterError,
      reason: 'disposed',
    );
  });

  testWidgets('assistantMain boots the overlay from the platform route', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue =
        '/assistant?source=assist&input=keyboard';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    app.assistantMain();
    await tester.pump();
    await tester.pump();

    final screen = tester.widget<AssistantScreen>(find.byType(AssistantScreen));
    expect(screen.autoListen, isFalse);
    expect(screen.controller.status, VoiceAssistantStatus.idle);
  });

  testWidgets('the overlay is shown in the language picked in the app', (
    tester,
  ) async {
    addTearDown(() => L10n.current = L10n.fallback);
    await showApp(tester, assist, locale: const Locale('es'));

    final context = tester.element(find.byType(AssistantScreen));
    expect(Localizations.localeOf(context), const Locale('es'));
    expect(L10n.current.localeName, 'es');
  });

  testWidgets('assistantMain reads the saved language', (tester) async {
    addTearDown(() => L10n.current = L10n.fallback);
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'hi'});
    tester.platformDispatcher.defaultRouteNameTestValue =
        '/assistant?source=assist&input=keyboard';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    app.assistantMain();
    await tester.pump();
    await tester.pump();

    final context = tester.element(find.byType(AssistantScreen));
    expect(Localizations.localeOf(context), const Locale('hi'));
  });
}
