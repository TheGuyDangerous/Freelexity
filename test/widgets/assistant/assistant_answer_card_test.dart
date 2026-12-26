import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/assistant/assistant_answer_card.dart';

import '../../helpers/l10n/l10n.dart';

import 'package:freelexity/models/answer_source.dart';
import 'package:freelexity/models/voice_answer.dart';

void main() {
  VoiceAnswer answerWith(int sourceCount) => VoiceAnswer(
    query: 'How fast is a cheetah?',
    summary: '- **Top speed:** about 110 km/h\n- Holds it for ~20 s',
    spokenText: 'Top speed: about 110 km/h.',
    sources: [
      for (var i = 0; i < sourceCount; i++)
        AnswerSource(
          title: 'Source $i',
          url: 'https://www.site$i.example/page',
        ),
    ],
  );

  Future<void> show(
    WidgetTester tester,
    VoiceAnswer answer, {
    VoidCallback? onOpenInApp,
    ValueChanged<AnswerSource>? onOpenSource,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AssistantAnswerCard(
            answer: answer,
            onOpenInApp: onOpenInApp ?? () {},
            onOpenSource: onOpenSource,
          ),
        ),
      ),
    );
  }

  testWidgets('shows the question and the summary as plain text', (
    tester,
  ) async {
    await show(tester, answerWith(1));

    expect(find.text('How fast is a cheetah?'), findsOneWidget);
    final summary = tester.widget<Text>(
      find.byKey(const ValueKey('assistant-answer-summary')),
    );
    expect(summary.data, 'Top speed: about 110 km/h. Holds it for ~20 s.');
    expect(summary.maxLines, 6, reason: 'compact');
  });

  testWidgets('lists at most three sources by site name', (tester) async {
    final tapped = <AnswerSource>[];
    await show(tester, answerWith(5), onOpenSource: tapped.add);

    expect(find.byType(ActionChip), findsNWidgets(3));
    expect(find.text('site0.example'), findsOneWidget);
    expect(find.text('site3.example'), findsNothing);

    await tester.tap(find.text('site2.example'));
    expect(tapped.single.title, 'Source 2');
  });

  testWidgets('hides the source row when there are none', (tester) async {
    await show(tester, answerWith(0));

    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets('"Open in app" calls back', (tester) async {
    var opened = 0;
    await show(tester, answerWith(1), onOpenInApp: () => opened++);

    await tester.tap(find.text('Open in app'));

    expect(opened, 1);
  });

  testWidgets('offers to open the answer in the app language', (tester) async {
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('es'),
        home: Scaffold(
          body: AssistantAnswerCard(answer: answerWith(1), onOpenInApp: () {}),
        ),
      ),
    );

    expect(find.text('Abrir en la app'), findsOneWidget);
    expect(find.text('Open in app'), findsNothing);
  });
}
