import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/widgets/thread/loading/loading_shimmer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/small_phones.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/follow_up_thread.dart';
import '../../../helpers/thread/loading_screen_page.dart';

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
    usePhone(tester, small);
    await tester.pumpWidget(
      localizedApp(
        home: ThreadLoadingScreen(query: 'jaguar', searchService: service),
      ),
    );
    await tester.pump();
    service.leaveCheck('jaguar');
    await tester.pumpAndSettle();

    expect(find.byType(LoadingShimmer), findsNothing);
    expect(find.text('jaguar'), findsOneWidget);
    expect(find.textContaining('Your question is safe'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(service.queries, ['jaguar', 'jaguar']);
    expect(find.byType(LoadingShimmer), findsOneWidget);

    service.leaveCheck('jaguar');
    await finishLoading(tester);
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
