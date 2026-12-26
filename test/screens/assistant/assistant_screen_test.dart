import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:freelexity/screens/assistant/voice_assistant_controller.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/assistant_settings.dart';
import 'package:freelexity/services/voice_assistant/speech_input.dart';
import 'package:freelexity/widgets/assistant/voice_circle.dart';

import '../../helpers/l10n.dart';
import '../../helpers/voice_assistant_fakes.dart';

void main() {
  late FakeSpeechInput input;
  late FakeAnswerEngine engine;
  late FakeSpeechOutput output;
  late VoiceAssistantController controller;
  late int dismissed;
  late List<VoiceAnswer> opened;
  late List<AnswerSource> openedSources;
  late int permissionSettings;
  late int appOpened;

  setUp(() {
    input = FakeSpeechInput();
    engine = FakeAnswerEngine();
    output = FakeSpeechOutput();
    controller = VoiceAssistantController(
      speechInput: input,
      answerEngine: engine,
      speechOutput: output,
    );
    dismissed = 0;
    opened = [];
    openedSources = [];
    permissionSettings = 0;
    appOpened = 0;
  });

  tearDown(() => output.finish());

  Future<void> showScreen(
    WidgetTester tester, {
    bool autoListen = true,
    AssistantSettings settings = const AssistantSettings(),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AssistantScreen(
          controller: controller,
          autoListen: autoListen,
          settings: settings,
          onDismiss: () => dismissed++,
          onOpenAnswer: opened.add,
          onOpenSource: openedSources.add,
          onOpenPermissionSettings: () => permissionSettings++,
          onOpenApp: () => appOpened++,
        ),
      ),
    );
    // Let the post-frame auto start and the fake futures run.
    await tester.pump();
    await tester.pump();
  }

  VoiceCircleMode circleMode(WidgetTester tester) =>
      tester.widget<VoiceCircle>(find.byType(VoiceCircle)).mode;

  Future<void> answer(WidgetTester tester, String words) async {
    input.say(words);
    input.finalWords = words;
    await tester.tap(find.byType(VoiceCircle));
    await tester.pump();
    await tester.pump();
  }

  group('settings', () {
    late List<String> haptics;

    setUp(() => haptics = []);

    void recordHaptics(WidgetTester tester) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    testWidgets('vibrates when it listens, answers and fails', (tester) async {
      recordHaptics(tester);
      await showScreen(tester);
      expect(haptics, ['HapticFeedbackType.lightImpact']);

      await answer(tester, 'capital of France');
      expect(haptics.last, 'HapticFeedbackType.mediumImpact');

      output.finish();
      await tester.pump();
      engine.searchError = const AnswerEngineException('offline');
      await tester.tap(find.byType(VoiceCircle));
      await tester.pump();
      await answer(tester, 'news');
      expect(haptics.last, 'HapticFeedbackType.heavyImpact');
    });

    testWidgets('does not vibrate with haptic feedback turned off', (
      tester,
    ) async {
      recordHaptics(tester);
      await showScreen(
        tester,
        settings: const AssistantSettings(hapticFeedback: false),
      );

      await answer(tester, 'capital of France');

      expect(controller.status, VoiceAssistantStatus.responding);
      expect(haptics, isEmpty);
    });

    testWidgets('moves where the circle is dragged and reports it', (
      tester,
    ) async {
      final positions = <double>[];
      await tester.pumpWidget(
        MaterialApp(
          home: AssistantScreen(
            controller: controller,
            autoListen: false,
            onDismiss: () => dismissed++,
            onPositionChanged: positions.add,
          ),
        ),
      );
      await tester.pump();
      final before = tester.getCenter(find.byType(VoiceCircle));

      await tester.drag(
        find.byKey(const ValueKey('assistant-drag')),
        const Offset(0, -200),
      );
      await tester.pump();

      final after = tester.getCenter(find.byType(VoiceCircle));
      // The circle follows the finger (less the drag's start slop).
      expect(after.dy, closeTo(before.dy - 200, 25));
      expect(positions.single, lessThan(AssistantSettings.bottom));
      expect(
        controller.status,
        VoiceAssistantStatus.idle,
        reason: 'a drag is no tap',
      );
    });

    testWidgets('opens where the circle was left', (tester) async {
      await showScreen(
        tester,
        autoListen: false,
        settings: const AssistantSettings(position: AssistantSettings.top),
      );

      final panel = tester.widget<Align>(
        find.byKey(const ValueKey('assistant-panel')),
      );
      expect(panel.alignment, Alignment.topCenter);
    });

    testWidgets('draws the circle in the size and motion picked', (
      tester,
    ) async {
      await showScreen(
        tester,
        settings: const AssistantSettings(
          circleSize: AssistantCircleSize.small,
          animation: AssistantAnimation.calm,
        ),
      );

      final circle = tester.widget<VoiceCircle>(find.byType(VoiceCircle));
      expect(circle.size, 96);
      expect(circle.intensity, 0.5);
    });
  });

  testWidgets('maps every controller status to a circle mode', (tester) async {
    expect(
      AssistantScreen.circleModeFor(VoiceAssistantStatus.idle),
      VoiceCircleMode.idle,
    );
    expect(
      AssistantScreen.circleModeFor(VoiceAssistantStatus.listening),
      VoiceCircleMode.listening,
    );
    expect(
      AssistantScreen.circleModeFor(VoiceAssistantStatus.processing),
      VoiceCircleMode.processing,
    );
    expect(
      AssistantScreen.circleModeFor(VoiceAssistantStatus.responding),
      VoiceCircleMode.responding,
    );
    expect(
      AssistantScreen.circleModeFor(VoiceAssistantStatus.error),
      VoiceCircleMode.idle,
    );
  });

  testWidgets('starts listening as soon as it opens', (tester) async {
    await showScreen(tester);

    expect(controller.status, VoiceAssistantStatus.listening);
    expect(circleMode(tester), VoiceCircleMode.listening);
    expect(find.text('Listening…'), findsOneWidget);

    input.say('what is the tallest');
    input.level(0.7);
    await tester.pump();

    expect(find.text('what is the tallest'), findsOneWidget);
    expect(find.text('Listening…'), findsNothing);
    expect(tester.widget<VoiceCircle>(find.byType(VoiceCircle)).level, 0.7);
  });

  testWidgets('waits for a tap when auto listen is off', (tester) async {
    await showScreen(tester, autoListen: false);

    expect(controller.status, VoiceAssistantStatus.idle);
    expect(circleMode(tester), VoiceCircleMode.idle);
    expect(find.text('Tap the circle and ask anything'), findsOneWidget);

    await tester.tap(find.byType(VoiceCircle));
    await tester.pump();

    expect(circleMode(tester), VoiceCircleMode.listening);
  });

  testWidgets('shows the loader and step while finding the answer', (
    tester,
  ) async {
    engine.searchGate = Completer();
    engine.summarizeGate = Completer();
    await showScreen(tester);

    await answer(tester, 'population of Tokyo');

    expect(circleMode(tester), VoiceCircleMode.processing);
    expect(find.byKey(const ValueKey('voice-circle-loader')), findsOneWidget);
    expect(find.text('population of Tokyo'), findsOneWidget);
    expect(find.text('Searching the web…'), findsOneWidget);

    engine.searchGate!.complete(engine.sources);
    await tester.pump();
    await tester.pump();
    expect(find.text('Putting the answer together…'), findsOneWidget);

    engine.summarizeGate!.complete('About 14 million people.');
    await tester.pump();
    await tester.pump();
    expect(circleMode(tester), VoiceCircleMode.responding);
  });

  testWidgets('shows the answer card while speaking and after', (tester) async {
    engine.summary = '## Paris\n**Paris** is the capital of France [1].';
    await showScreen(tester);

    await answer(tester, 'capital of France');

    expect(circleMode(tester), VoiceCircleMode.responding);
    expect(output.spoken, ['Paris. Paris is the capital of France.']);
    final summary = tester.widget<Text>(
      find.byKey(const ValueKey('assistant-answer-summary')),
    );
    expect(summary.data, 'Paris. Paris is the capital of France.');
    expect(
      find.text('capital of France'),
      findsOneWidget,
      reason: 'the question heads the card',
    );
    expect(find.text('en.wikipedia.org'), findsOneWidget);
    expect(find.text('Open in app'), findsOneWidget);

    output.finish();
    await tester.pump();
    await tester.pump();

    expect(circleMode(tester), VoiceCircleMode.idle);
    expect(
      find.byKey(const ValueKey('assistant-answer-summary')),
      findsOneWidget,
    );
  });

  testWidgets('"Open in app" stops the voice and hands over the answer', (
    tester,
  ) async {
    await showScreen(tester);
    await answer(tester, 'capital of France');

    await tester.tap(find.byKey(const ValueKey('assistant-open-in-app')));
    await tester.pump();

    expect(output.stopCalls, 1);
    expect(opened.single.query, 'capital of France');
    expect(dismissed, 0);
  });

  testWidgets('a source chip opens that source', (tester) async {
    await showScreen(tester);
    await answer(tester, 'capital of France');

    await tester.tap(find.byKey(const ValueKey('assistant-source-0')));
    await tester.pump();

    expect(openedSources.single.url, 'https://en.wikipedia.org/wiki/Paris');
  });

  testWidgets('a denied microphone offers the settings', (tester) async {
    input.readiness = SpeechReadiness.permissionDenied;
    await showScreen(tester);

    expect(find.byKey(const ValueKey('assistant-error')), findsOneWidget);
    expect(
      find.text(
        VoiceAssistantError.defaultMessage(
          VoiceAssistantErrorKind.permissionDenied,
        ),
      ),
      findsOneWidget,
    );
    expect(circleMode(tester), VoiceCircleMode.idle);

    await tester.tap(find.text('Open settings'));
    expect(permissionSettings, 1);
  });

  testWidgets('missing API keys send the user to the app', (tester) async {
    engine.searchError = const AnswerEngineNotConfiguredException(
      'Add a Groq API key.',
    );
    await showScreen(tester);
    await answer(tester, 'anything');

    expect(find.text('Add a Groq API key.'), findsOneWidget);
    await tester.tap(find.text('Open Freelexity'));
    expect(appOpened, 1);
  });

  testWidgets('other errors can be retried', (tester) async {
    engine.sources = [];
    await showScreen(tester);
    await answer(tester, 'qwxzv');
    expect(find.text("I couldn't find anything for that."), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();

    expect(controller.status, VoiceAssistantStatus.listening);
    expect(find.byKey(const ValueKey('assistant-error')), findsNothing);
  });

  testWidgets('tapping the backdrop cancels and dismisses', (tester) async {
    await showScreen(tester);

    await tester.tapAt(const Offset(20, 20));
    await tester.pump();

    expect(input.cancelCalls, 1);
    expect(controller.status, VoiceAssistantStatus.idle);
    expect(dismissed, 1);
  });

  testWidgets('the close button cancels and dismisses', (tester) async {
    await showScreen(tester);
    await answer(tester, 'capital of France');

    await tester.tap(find.byKey(const ValueKey('assistant-close')));
    await tester.pump();

    expect(output.stopCalls, 1);
    expect(dismissed, 1);
  });

  testWidgets('closes even when the mic fails to stop', (tester) async {
    await showScreen(tester);
    expect(controller.status, VoiceAssistantStatus.listening);
    input.cancelError = StateError('recogniser gone');

    await tester.tap(find.byKey(const ValueKey('assistant-close')));
    await tester.pump();

    expect(input.cancelCalls, 1);
    expect(dismissed, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving the overlay stops listening', (tester) async {
    await showScreen(tester);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();

    expect(input.cancelCalls, 1);
    expect(controller.status, VoiceAssistantStatus.idle);
    expect(dismissed, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  group('in other languages', () {
    Future<void> showIn(WidgetTester tester, Locale locale) async {
      usePhoneSize(tester);
      await tester.pumpWidget(
        localizedApp(
          locale: locale,
          home: AssistantScreen(
            controller: controller,
            autoListen: false,
            onDismiss: () => dismissed++,
            onOpenPermissionSettings: () => permissionSettings++,
            onOpenApp: () => appOpened++,
          ),
        ),
      );
      await tester.pump();
    }

    for (final locale in translatedLocales) {
      testWidgets('invites a question in ${locale.languageCode}', (
        tester,
      ) async {
        final strings = stringsFor(locale.languageCode);
        await showIn(tester, locale);

        expect(find.text(strings.assistantHintIdle), findsOneWidget);
        expect(
          find.bySemanticsLabel(strings.assistantCircleIdle('Freelexity')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<IconButton>(find.byKey(const ValueKey('assistant-close')))
              .tooltip,
          strings.dialogClose,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a denied microphone is explained in Spanish', (tester) async {
      input.readiness = SpeechReadiness.permissionDenied;
      await showIn(tester, const Locale('es'));

      await controller.startListening();
      await tester.pump();

      expect(
        find.text('Freelexity necesita acceso al micrófono para oírte.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Abrir ajustes'));
      expect(permissionSettings, 1);
    });

    testWidgets('a failed search can be retried in Hindi', (tester) async {
      engine.sources = [];
      await showIn(tester, const Locale('hi'));
      await controller.startListening();
      await tester.pump();
      await answer(tester, 'qwxzv');

      expect(find.text('इसके बारे में कुछ नहीं मिला।'), findsOneWidget);
      await tester.tap(find.text('फिर से कोशिश करें'));
      await tester.pump();
      await tester.pump();
      expect(controller.status, VoiceAssistantStatus.listening);
    });

    testWidgets('says what it is doing in French', (tester) async {
      final searching = Completer<List<AnswerSource>>();
      engine.searchGate = searching;
      await showIn(tester, const Locale('fr'));
      input.finalWords = 'capitale de la France';
      await tester.tap(find.byType(VoiceCircle));
      await tester.pump();
      expect(find.text('Écoute en cours…'), findsOneWidget);

      await tester.tap(find.byType(VoiceCircle));
      await tester.pump();
      await tester.pump();
      expect(find.text('Recherche sur le Web…'), findsOneWidget);
      searching.complete([]);
      await tester.pump();
    });
  });
}
