import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_controller_setup.dart';
import '../../helpers/assistant/assistant_overlay.dart';
import '../../helpers/l10n/l10n.dart';

import 'package:freelexity/models/answer_source.dart';

void main() {
  setUpAssistantOverlay();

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
    testWidgets('invites a question in ${locale.languageCode}', (tester) async {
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
}
