import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/widgets/thread/part_failed.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/live_thread.dart';
import '../../../helpers/thread/slow_related_questions.dart';

void main() {
  late FakeSearchService service;
  late SlowRelatedQuestions related;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    service = FakeSearchService();
    related = SlowRelatedQuestions();
  });

  testWidgets('questions that were found stay when the rest fails', (
    tester,
  ) async {
    await openLiveThread(tester, service, relatedQuestions: related);
    service.answer('jaguar');
    await settleThread(tester);
    related.onFound!(['How fast is it?']);
    related.reply.completeError(const SummarizationException('Too many'));
    await settleThread(tester);

    expect(find.text('How fast is it?'), findsOneWidget);
    expect(find.byType(PartFailed), findsNothing);
    await closeThread(tester);
  });

  testWidgets('a failed question waits until the running one is done', (
    tester,
  ) async {
    await openLiveThread(tester, service, relatedQuestions: related);
    service.fail('jaguar');
    await settleThread(tester);
    await tester.enterText(find.byType(TextField), 'puma');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settleThread(tester);

    PartFailed failed() =>
        tester.widget(find.byType(PartFailed, skipOffstage: false));
    expect(failed().onRetry, isNull);

    service.answer('puma');
    await settleThread(tester);
    expect(failed().onRetry, isNotNull);
    await closeThread(tester);
  });
}
