import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/services/voice_assistant/question_handoff.dart';
import 'package:freelexity/widgets/assistant/assistant_answer_receiver.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('goes on with a question from the voice overlay, once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await const QuestionHandoff().save('capital of Peru');

    await tester.pumpWidget(
      const MaterialApp(home: AssistantAnswerReceiver(child: Text('Home'))),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    final screen = tester.widget<ThreadLoadingScreen>(
      find.byType(ThreadLoadingScreen),
    );
    expect(screen.query, 'capital of Peru');
    expect(await const QuestionHandoff().take(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  test('an old question is not asked any more', () async {
    final before = DateTime.now().subtract(const Duration(minutes: 11));
    SharedPreferences.setMockInitialValues({
      'assistantQuestion': 'capital of Peru',
      'assistantQuestionSavedAt': before.millisecondsSinceEpoch,
    });
    expect(await const QuestionHandoff().take(), isNull);
  });
}
