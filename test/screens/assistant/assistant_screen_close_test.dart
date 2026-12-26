import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_controller_setup.dart';
import '../../helpers/assistant/assistant_overlay.dart';

void main() {
  setUpAssistantOverlay();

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
}
