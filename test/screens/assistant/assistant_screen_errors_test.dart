import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_error.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_controller_setup.dart';
import '../../helpers/assistant/assistant_overlay.dart';

void main() {
  setUpAssistantOverlay();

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
}
