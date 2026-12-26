import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SearchServiceSetup();
  });

  testWidgets('leaving the check is not reported as an error', (tester) async {
    setup.provider.failure = const SearchCheckLeftException(
      SearchProviderType.google,
    );
    final context = await openSearchCaller(tester);

    await expectLater(
      setup.build().performSearch(context, 'flutter'),
      throwsA(isA<SearchCheckLeftException>()),
    );
    expect(setup.errors, isEmpty);
  });

  testWidgets('a failing summary closes only the loading screen', (
    tester,
  ) async {
    setup.groq.failure = Exception('Groq is down');
    final context = await openSearchCaller(tester);

    final result = await searchFromCaller(tester, setup.build(), context);

    expect(result, isNull);
    expectBackHome();
    expect(setup.errors.single, contains('check your internet connection'));
  });

  testWidgets('a summarizer error is shown in its own words', (tester) async {
    setup.groq.failure = const SummarizationException('Groq needs a key.');
    final context = await openSearchCaller(tester);

    final result = await searchFromCaller(tester, setup.build(), context);

    expect(result, isNull);
    expectBackHome();
    expect(setup.errors, ['Groq needs a key.']);
  });
}
