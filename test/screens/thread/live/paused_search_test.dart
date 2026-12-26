import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/thread/answer/answer_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    service = FakeSearchService();
  });

  testWidgets('a closed check keeps the question, ready to try again', (
    tester,
  ) async {
    await openLiveThread(tester, service);
    service.leaveCheck('jaguar');
    await tester.pumpAndSettle();

    expect(find.byType(AnswerSkeleton), findsNothing);
    expect(find.text('jaguar'), findsOneWidget);
    expect(find.textContaining('Your question is safe'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await settleThread(tester);
    expect(service.queries, ['jaguar', 'jaguar']);
    expect(find.byType(AnswerSkeleton), findsOneWidget);
    await closeThread(tester);
  });

  testWidgets('a follow-up keeps its question too', (tester) async {
    await pumpFollowUpThread(tester, service, related: ['How fast?']);
    await tester.tap(find.text('How fast?'));
    await tester.pump();
    service.leaveCheck('How fast?');
    await tester.pumpAndSettle();

    expect(inSection('How fast?', 'Try again'), findsOneWidget);
    expect(find.textContaining('Your question is safe'), findsOneWidget);
  });
}
