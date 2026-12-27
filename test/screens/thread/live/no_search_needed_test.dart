import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_screen.dart';
import 'package:freelexity/widgets/thread/answer/answer_skeleton.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/themed_app.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/live_thread.dart';

void main() {
  testWidgets('a greeting only waits for its answer', (tester) async {
    SharedPreferences.setMockInitialValues(chosenModel);
    mockTtsChannel();
    final service = FakeSearchService();
    await tester.pumpWidget(
      themedApp(ThreadScreen(query: 'hello', searchService: service)),
    );
    await settleThread(tester);

    expect(find.byType(AnswerSkeleton), findsOneWidget);
    expect(find.text('Writing the answer...'), findsOneWidget);
    expect(find.text('Sources'), findsNothing);
    expect(find.text('Related'), findsNothing);

    service.answer('hello');
    await tester.pumpAndSettle();
    expect(find.text('Answer to hello'), findsOneWidget);
    expect(service.imageSearches, isEmpty);
    expect(find.text('Related'), findsNothing);
  });
}
