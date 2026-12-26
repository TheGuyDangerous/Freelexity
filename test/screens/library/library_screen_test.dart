import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/widgets/library/empty_state.dart';
import 'package:freelexity/widgets/library/history_list.dart';
import 'package:freelexity/widgets/library/incognito_message.dart';
import 'package:freelexity/widgets/library/offline_label.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/library/library_page.dart';

void main() {
  setUp(fillLibrary);

  testWidgets('merges saved threads and history, newest first', (tester) async {
    await pumpLibrary(tester);

    expect(find.text('Library'), findsOneWidget);
    expect(shownQueries(tester), [
      'Newest search',
      'Saved jaguar',
      'Older search',
    ]);
    expect(find.byType(OfflineLabel), findsOneWidget);
    final saved = tester
        .widget<HistoryList>(find.byType(HistoryList))
        .searchHistory
        .firstWhere((item) => item['query'] == 'Saved jaguar');
    expect(saved['isSaved'], isTrue);
  });

  testWidgets('shows the empty state when there is no history', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await pumpLibrary(tester);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.byType(HistoryList), findsNothing);
  });

  testWidgets('hides history in incognito mode', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('incognitoMode', true);
    await pumpLibrary(tester);

    expect(find.byType(IncognitoMessage), findsOneWidget);
    expect(find.text('Newest search'), findsNothing);
  });
}
