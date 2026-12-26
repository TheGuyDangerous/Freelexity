import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/plugin_mocks.dart';
import '../../../helpers/app/toast_texts.dart';
import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/search/fake_internet.dart';
import '../../../helpers/search/search_caller_page.dart';

void main() {
  late List<MethodCall> toasts;

  setUp(() {
    chooseLocalModel();
    toasts = mockToastChannel();
  });

  testWidgets('shows the summarizer error and leaves the loading page', (
    tester,
  ) async {
    final internet = FakeInternet(chatStatus: 404);
    final context = await openSearchCaller(tester);

    final result = await internet.search(tester, context);
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(
      toastTexts(toasts).single,
      contains('model "llama3.2:1b" not found'),
    );
    expect(find.text('caller'), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('asks for the missing key in the app language', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final strings = useLocale('hi');
    final context = await openSearchCaller(tester);

    final result = await FakeInternet().search(tester, context);

    expect(result, isNull);
    expect(toastTexts(toasts), [strings.searchMissingApiKey('Brave Search')]);
    expect(toastTexts(toasts).single, contains('Brave Search API कुंजी'));
    expectBackHome();
  });

  testWidgets('reports a failed Brave search in the app language', (
    tester,
  ) async {
    final strings = useLocale('fr');
    final internet = FakeInternet(braveStatus: 404);
    final context = await openSearchCaller(tester);

    final result = await internet.search(tester, context);

    expect(result, isNull);
    expect(toastTexts(toasts), [
      strings.searchHttpError('Brave Search', '404'),
    ]);
    expect(toastTexts(toasts).single, contains('a renvoyé une erreur (404)'));
    expectBackHome();
  });
}
