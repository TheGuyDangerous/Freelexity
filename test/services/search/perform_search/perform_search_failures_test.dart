import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  testWidgets('a missing Brave key closes only the loading screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final context = await openSearchCaller(tester);

    final result = await searchFromCaller(tester, setup.build(), context);

    expect(result, isNull);
    expectBackHome();
    expect(setup.errors.single, contains('Brave Search API key'));
  });

  testWidgets('a failing summary closes only the loading screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.writer.failure = Exception('It is down');
    final context = await openSearchCaller(tester);

    final result = await searchFromCaller(tester, setup.build(), context);

    expect(result, isNull);
    expectBackHome();
    expect(setup.errors.single, contains('check your internet connection'));
  });

  testWidgets('a summarizer error is shown in its own words', (tester) async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.writer.failure = const SummarizationException(
      'The model is missing.',
    );
    final context = await openSearchCaller(tester);

    final result = await searchFromCaller(tester, setup.build(), context);

    expect(result, isNull);
    expectBackHome();
    expect(setup.errors, ['The model is missing.']);
  });
}
