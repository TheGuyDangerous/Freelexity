import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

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

  testWidgets('says in the app language that nothing was found', (
    tester,
  ) async {
    final strings = useLocale('hi');
    final internet = FakeInternet()..provider.results = [];
    final context = await openSearchCaller(tester);

    final result = await internet.search(tester, context);

    expect(result, isNull);
    expect(toastTexts(toasts), [strings.searchNoResults]);
    expect(internet.chatRequests, isEmpty);
    expectBackHome();
  });

  testWidgets('reports a failed search in the app language', (tester) async {
    final strings = useLocale('fr');
    final internet = FakeInternet()
      ..provider.failure = const SearchNetworkException(
        SearchProviderType.google,
      );
    final context = await openSearchCaller(tester);

    final result = await internet.search(tester, context);

    expect(result, isNull);
    expect(toastTexts(toasts), [strings.searchUnreachable('Google')]);
    expectBackHome();
  });
}
