import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_controller_setup.dart';
import '../../helpers/assistant/assistant_overlay.dart';

void main() {
  setUpAssistantOverlay();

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

  testWidgets('maps every controller status to a circle mode', (tester) async {
    expect(
      VoiceCircleMode.forStatus(VoiceAssistantStatus.idle),
      VoiceCircleMode.idle,
    );
    expect(
      VoiceCircleMode.forStatus(VoiceAssistantStatus.listening),
      VoiceCircleMode.listening,
    );
    expect(
      VoiceCircleMode.forStatus(VoiceAssistantStatus.processing),
      VoiceCircleMode.processing,
    );
    expect(
      VoiceCircleMode.forStatus(VoiceAssistantStatus.responding),
      VoiceCircleMode.responding,
    );
    expect(
      VoiceCircleMode.forStatus(VoiceAssistantStatus.error),
      VoiceCircleMode.idle,
    );
  });
}
