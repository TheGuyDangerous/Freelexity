import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_controller_setup.dart';
import '../../helpers/assistant/assistant_overlay.dart';

void main() {
  setUpAssistantOverlay();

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
}
