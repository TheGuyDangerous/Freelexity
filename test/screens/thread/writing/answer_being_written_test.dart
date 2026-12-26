import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/thread/loading/loading_shimmer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/themed_app.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';

Map<String, dynamic> _draft(String summary) => {
  'searchResults': <Map<String, dynamic>>[],
  'summary': summary,
  'model': 'Opus 5.5',
};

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

  testWidgets('the first answer grows on the loading screen', (tester) async {
    await tester.pumpWidget(
      themedApp(ThreadLoadingScreen(query: 'jaguar', searchService: service)),
    );
    await tester.pump();
    expect(find.byType(LoadingShimmer), findsOneWidget);

    service.onDraft!(_draft('Jaguars'));
    await tester.pump();
    service.onDraft!(_draft('Jaguars are cats'));
    await tester.pump();

    expect(find.byType(LoadingShimmer), findsNothing);
    expect(find.text('jaguar'), findsOneWidget);
    expect(find.text('Jaguars are cats'), findsOneWidget);
    expect(find.text('Written by Opus 5.5'), findsOneWidget);

    service.answer('jaguar', model: 'Opus 4.8');
    await tester.pumpAndSettle();
    expect(find.byType(ThreadScreen), findsOneWidget);
    expect(find.text('Written by Opus 4.8'), findsOneWidget);
  });

  testWidgets('a follow-up answer grows in its place', (tester) async {
    await pumpFollowUpThread(tester, service);
    await tester.enterText(find.byType(TextField), 'where');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    service.onDraft!(_draft('In the'));
    await tester.pump();
    expect(inSection('where', 'In the'), findsOneWidget);
    expect(inSection('where', 'Written by Opus 5.5'), findsOneWidget);

    service.fail('where');
    await tester.pumpAndSettle();
    expect(find.text('In the'), findsNothing);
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
