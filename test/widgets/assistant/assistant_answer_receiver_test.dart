import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/assistant_handoff.dart';
import 'package:freelexity/widgets/assistant/assistant_answer_receiver.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const answer = VoiceAnswer(
    query: 'capital of France',
    summary: 'Paris.',
    spokenText: 'Paris.',
    sources: [],
  );

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> showHome(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AssistantAnswerReceiver(
          threadBuilder: (answer) => Text('Thread: ${answer.query}'),
          child: const Text('Home'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> comeBack(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('opens the thread of an answer waiting at start', (tester) async {
    await const AssistantHandoff().save(answer);

    await showHome(tester);

    expect(find.text('Thread: capital of France'), findsOneWidget);
  });

  testWidgets('opens it when the app comes back to the front, above others', (
    tester,
  ) async {
    await showHome(tester);
    unawaited(
      Navigator.of(tester.element(find.text('Home'))).push(
        MaterialPageRoute<void>(builder: (_) => const Text('Library item')),
      ),
    );
    await tester.pumpAndSettle();

    await const AssistantHandoff().save(answer);
    await comeBack(tester);

    expect(find.text('Thread: capital of France'), findsOneWidget);
    expect(
      find.text('Library item', skipOffstage: false),
      findsNothing,
      reason: 'screens above the home screen are closed first',
    );

    // Once shown, coming back again does not open it twice.
    Navigator.of(tester.element(find.text('Thread: capital of France'))).pop();
    await tester.pumpAndSettle();
    await comeBack(tester);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('does nothing without an answer', (tester) async {
    await showHome(tester);
    await comeBack(tester);

    expect(find.text('Home'), findsOneWidget);
  });
}
