import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/question_handoff.dart';

import '../../helpers/assistant/assistant_app_page.dart';
import '../../helpers/assistant/assistant_controller_setup.dart';

void main() {
  setUpAssistantApp();

  testWidgets('a question Google wants a check for goes on in the app', (
    tester,
  ) async {
    engine.searchError = const AnswerEngineCheckException('Open the app.');
    await showApp(tester, assist);
    await getAnswer(tester);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Open the app.'), findsOneWidget);

    await tester.tap(find.text('Open Freelexity'));
    await tester.pump();

    expect(platformCalls, contains('openApp'));
    expect(await const QuestionHandoff().take(), 'capital of France');
  });

  testWidgets('a cancelled question stops its search', (tester) async {
    await showApp(tester, assist);
    await getAnswer(tester);
    expect(engine.isCancelled(), isFalse);

    await controller.cancel();

    expect(engine.isCancelled(), isTrue);
  });
}
