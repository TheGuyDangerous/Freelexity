import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    service = FakeSearchService();
  });

  String? stage(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('searchStage'))).data;

  testWidgets('names each step of the search', (tester) async {
    await openLiveThread(tester, service);
    expect(stage(tester), 'Searching Google...');

    service.onStage!(SearchStage.reading);
    await tester.pump();
    expect(stage(tester), 'Reading the top pages...');

    service.onStage!(SearchStage.summarizing);
    await tester.pump();
    expect(stage(tester), 'Writing the answer...');
    await closeThread(tester);
  });

  testWidgets('names the step in the app language', (tester) async {
    await openLiveThread(tester, service, locale: const Locale('hi'));

    expect(stage(tester), stringsFor('hi').threadStageSearching('Google'));
    await closeThread(tester);
  });

  testWidgets('says when a step takes a while', (tester) async {
    await openLiveThread(tester, service);
    final hint = find.byKey(const Key('slowSearchHint'));
    expect(hint, findsNothing);

    await tester.pump(const Duration(seconds: 13));
    expect(hint, findsOneWidget);

    service.onStage!(SearchStage.summarizing);
    await tester.pump();
    expect(hint, findsNothing, reason: 'each step has its own time');

    await tester.pump(const Duration(seconds: 13));
    expect(hint, findsOneWidget);
    service.onDraft!(draft(summary: 'Jaguars are big', model: 'Claude'));
    await tester.pump();
    expect(hint, findsNothing, reason: 'the answer is being written');
    await closeThread(tester);
  });
}
