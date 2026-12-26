import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/assistant/assistant_screen.dart';
import 'package:freelexity/services/voice_assistant/settings/assistant_settings.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle.dart';
import 'package:freelexity/widgets/assistant/voice_circle/voice_circle_mode.dart';
import 'package:material_ui/material_ui.dart';

import 'assistant_controller_setup.dart';

import 'package:freelexity/models/answer_source.dart';
import 'package:freelexity/models/voice_answer.dart';

late int dismissed;
late List<VoiceAnswer> opened;
late List<AnswerSource> openedSources;
late int permissionSettings;
late int appOpened;

void setUpAssistantOverlay() {
  setUpAssistantController();
  setUp(() {
    dismissed = 0;
    opened = [];
    openedSources = [];
    permissionSettings = 0;
    appOpened = 0;
  });
}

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
