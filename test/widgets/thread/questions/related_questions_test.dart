import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/questions/related_questions.dart';

import '../../../helpers/l10n/l10n.dart';

Widget related(List<String> questions, {void Function(String)? onSelected}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: RelatedQuestions(
          questions: questions,
          onQuestionSelected: onSelected ?? (_) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders nothing when there are no questions', (tester) async {
    await tester.pumpWidget(related([]));

    expect(find.text('Related'), findsNothing);
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('lists each question under a Related heading', (tester) async {
    await tester.pumpWidget(
      related(['How fast can a jaguar run?', 'Where do jaguars live?']),
    );

    expect(find.text('Related'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(2));
    expect(find.text('How fast can a jaguar run?'), findsOneWidget);
    expect(find.text('Where do jaguars live?'), findsOneWidget);
  });

  testWidgets('reports the question that was tapped', (tester) async {
    final selected = <String>[];
    await tester.pumpWidget(
      related([
        'How fast can a jaguar run?',
        'Where do jaguars live?',
      ], onSelected: selected.add),
    );

    await tester.tap(find.text('Where do jaguars live?'));

    expect(selected, ['Where do jaguars live?']);
  });

  testWidgets('shows the related heading in French', (tester) async {
    await tester.pumpWidget(
      localizedApp(
        locale: const Locale('fr'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RelatedQuestions(
              questions: const ['Pourquoi ?'],
              onQuestionSelected: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Questions associées'), findsOneWidget);
    expect(find.text('Related'), findsNothing);
  });
}
