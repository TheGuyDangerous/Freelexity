import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/widgets/model_picker/model_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/l10n/l10n.dart';
import '../../helpers/llm/chosen_model.dart';
import '../../helpers/llm/fake_claude.dart';
import '../../helpers/llm/model_picker_page.dart';
import '../../helpers/thread/fake_search_service.dart';
import '../../helpers/thread/follow_up_thread.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    saveClaudeKey();
    useModelFolder();
    mockTtsChannel();
    service = FakeSearchService();
  });

  Future<void> search(WidgetTester tester) async {
    await tester.pumpWidget(localizedApp(home: const Text('home')));
    final page = MaterialPageRoute<void>(
      builder: (_) =>
          ThreadLoadingScreen(query: 'jaguar', searchService: service),
    );
    unawaited(Navigator.of(tester.element(find.text('home'))).push(page));
    await waitForModelSheet(tester);
    expect(service.queries, isEmpty);
  }

  testWidgets('a question goes on once a model is chosen', (tester) async {
    await search(tester);
    await tester.tap(find.byKey(const Key('model-claude-opus-5-5')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ModelSheet), findsNothing);
    expect(service.queries, ['jaguar']);
    service.fail('jaguar');
    await tester.pumpAndSettle();
  });

  testWidgets('without a choice it goes back and searches nothing', (
    tester,
  ) async {
    await search(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(find.byType(ThreadLoadingScreen), findsNothing);
    expect(service.queries, isEmpty);
  });

  testWidgets('a typed follow-up stays while no model is chosen', (
    tester,
  ) async {
    await pumpFollowUpThread(tester, service);
    await tester.enterText(find.byType(TextField), 'and lions?');
    await tester.tap(find.byType(IconButton).last);
    await waitForModelSheet(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(find.text('and lions?'), findsOneWidget);
    expect(service.queries, isEmpty);
  });

  testWidgets('a chosen model is not asked for again', (tester) async {
    SharedPreferences.setMockInitialValues(chosenModel);
    await pumpFollowUpThread(tester, service);
    await tester.enterText(find.byType(TextField), 'and lions?');
    await tester.tap(find.byType(IconButton).last);
    await tester.pump();

    expect(find.byType(ModelSheet), findsNothing);
    expect(service.queries, ['and lions?']);
    service.fail('and lions?');
    await tester.pumpAndSettle();
  });
}
