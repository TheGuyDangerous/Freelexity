import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/thread/thread_loading_screen.dart';
import 'package:freelexity/services/search/search_answer_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/pump.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/llm/chosen_model.dart';
import '../../../helpers/thread/fake_search_service.dart';
import '../../../helpers/thread/loading_screen_page.dart';

void main() {
  late FakeSearchService service;

  setUp(() {
    SharedPreferences.setMockInitialValues(chosenModel);
    service = FakeSearchService();
  });

  Future<void> search(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      localizedApp(
        locale: locale,
        home: ThreadLoadingScreen(
          query: 'jaguar',
          searchService: service,
          slowAfter: const Duration(seconds: 12),
        ),
      ),
    );
    await pumpUntil(tester, () => service.queries.isNotEmpty);
    await tester.pump();
  }

  String? stage(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('searchStage'))).data;

  testWidgets('names each step of the search', (tester) async {
    await search(tester);
    expect(stage(tester), 'Searching Brave...');
    expect(find.byKey(const Key('googleSlowSearchHint')), findsNothing);

    service.onStage!(SearchStage.reading);
    await tester.pump();
    expect(stage(tester), 'Reading the top pages...');

    service.onStage!(SearchStage.summarizing);
    await tester.pump();
    expect(stage(tester), 'Writing the answer...');

    service.fail('jaguar');
    await finishLoading(tester);
  });

  testWidgets('says that Google takes a little longer', (tester) async {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'searchProvider': 'google',
    });
    await search(tester, locale: const Locale('fr'));

    expect(stage(tester), 'Recherche sur Google...');
    expect(find.text(stringsFor('fr').threadGoogleSlowHint), findsOneWidget);

    service.onStage!(SearchStage.reading);
    await tester.pump();
    expect(
      find.byKey(const Key('googleSlowSearchHint')),
      findsNothing,
      reason: 'Google is done once the pages are read',
    );

    service.fail('jaguar');
    await finishLoading(tester);
  });

  testWidgets('says when a search takes a while', (tester) async {
    await search(tester);
    expect(find.byKey(const Key('slowSearchHint')), findsNothing);

    await tester.pump(const Duration(seconds: 13));

    expect(find.text(stringsFor('en').threadTakingLong), findsOneWidget);
    service.fail('jaguar');
    await finishLoading(tester);
  });
}
