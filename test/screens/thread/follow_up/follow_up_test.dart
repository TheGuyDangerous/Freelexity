import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';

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

  testWidgets('a failed follow-up keeps the thread and can be tried again', (
    tester,
  ) async {
    await pumpFollowUpThread(tester, service);
    await tester.enterText(find.byType(TextField), 'where do they live');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    service.fail('where do they live');
    await tester.pumpAndSettle();

    expect(find.byType(ThreadScreen), findsOneWidget);
    expect(find.text('Answer to jaguar'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.text('Try again'), findsNothing);
    service.answer('where do they live');
    await tester.pumpAndSettle();

    expect(
      inSection('where do they live', 'Answer to where do they live'),
      findsOneWidget,
    );
    expect(sectionOf('where do they live'), findsOneWidget);
  });

  testWidgets('a saved question without an answer can be tried again', (
    tester,
  ) async {
    await pumpFollowUpThread(
      tester,
      service,
      sections: [
        {'query': 'jaguar', 'summary': 'Answer to jaguar'},
        {'query': 'puma', 'summary': null},
      ],
    );

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(service.queries, ['puma']);
  });

  testWidgets('says in the app language that a question failed', (
    tester,
  ) async {
    await pumpFollowUpThread(
      tester,
      service,
      locale: const Locale('hi'),
      sections: [
        {'query': 'jaguar', 'summary': 'Answer to jaguar'},
        {'query': 'puma', 'summary': null},
      ],
    );

    expect(find.text('इस सवाल का जवाब नहीं मिल सका।'), findsOneWidget);
    expect(find.text('फिर से कोशिश करें'), findsOneWidget);
  });
}
