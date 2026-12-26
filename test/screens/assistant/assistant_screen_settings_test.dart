import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';

import '../../helpers/assistant/assistant_controller_setup.dart';
import '../../helpers/assistant/assistant_overlay.dart';

import 'package:freelexity/services/voice_assistant/settings/assistant_choices.dart';

void main() {
  setUpAssistantOverlay();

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

  testWidgets('draws the circle in the size and motion picked', (tester) async {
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
}
