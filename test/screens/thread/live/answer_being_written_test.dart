import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/answer/answer_skeleton.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'enableImageSearch': false,
    });
    service = FakeSearchService();
    mockTtsChannel();
  });

  testWidgets('the first answer grows word by word', (tester) async {
    await openLiveThread(tester, service);
    expect(find.byType(AnswerSkeleton), findsOneWidget);

    service.onDraft!(draft(summary: 'Jaguars are', model: 'Opus 5.5'));
    await settleThread(tester);
    expect(find.byType(AnswerSkeleton), findsNothing);
    expect(find.text('Jaguars'), findsOneWidget);
    expect(find.text('Written by Opus 5.5'), findsOneWidget);

    service.onDraft!(draft(summary: 'Jaguars are **big ca'));
    await settleThread(tester);
    expect(find.text('Jaguars are big'), findsOneWidget);

    service.answer('jaguar', model: 'Opus 4.8');
    await tester.pumpAndSettle();
    expect(find.text('Answer to jaguar'), findsOneWidget);
    expect(find.text('Written by Opus 4.8'), findsOneWidget);
  });

  testWidgets('with the setting off it appears at once', (tester) async {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'writeAnswerLive': false,
    });
    await openLiveThread(tester, service);

    service.onDraft!(draft(summary: 'Jaguars are big'));
    await settleThread(tester);
    expect(find.byType(AnswerSkeleton), findsOneWidget);
    expect(find.textContaining('Jaguars'), findsNothing);

    service.answer('jaguar');
    await settleThread(tester);
    expect(find.text('Answer to jaguar'), findsOneWidget);
    await closeThread(tester);
  });

  testWidgets('a follow-up answer grows in its place', (tester) async {
    await pumpFollowUpThread(tester, service);
    await tester.enterText(find.byType(TextField), 'where');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    service.onDraft!(draft(summary: 'In the', model: 'Opus 5.5'));
    await tester.pump();
    expect(inSection('where', 'In'), findsOneWidget);
    expect(inSection('where', 'Written by Opus 5.5'), findsOneWidget);

    service.fail('where');
    await tester.pumpAndSettle();
    expect(find.text('In'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a saved thread still names its models', (tester) async {
    await pumpFollowUpThread(
      tester,
      service,
      sections: [
        {'query': 'jaguar', 'summary': 'Cats', 'model': 'Haiku 5.5'},
        {'query': 'puma', 'summary': 'Cats too'},
      ],
    );

    expect(inSection('jaguar', 'Written by Haiku 5.5'), findsOneWidget);
    expect(find.byKey(const Key('answer-model')), findsOneWidget);
  });
}
