import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/assistant/assistant_app_page.dart';
import '../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantApp();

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
}
