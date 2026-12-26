import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/search/search_error.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/l10n/l10n.dart';
import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SearchServiceSetup();
  });

  testWidgets('hands every failure to the thread', (tester) async {
    const left = SearchCheckLeftException(SearchProviderType.google);
    setup.provider.failure = left;
    final context = await openSearchCaller(tester);
    final service = setup.build();

    await expectLater(
      service.performSearch(context, 'flutter'),
      throwsA(same(left)),
    );
    await expectLater(service.searchImages('flutter'), throwsA(same(left)));
  });

  testWidgets('shows the sources before the summary fails', (tester) async {
    const needsKey = SummarizationException('Groq needs a key.');
    setup.writer.failure = needsKey;
    final context = await openSearchCaller(tester);
    final drafts = <Map<String, dynamic>>[];

    await expectLater(
      setup.build().performSearch(context, 'flutter', onDraft: drafts.add),
      throwsA(same(needsKey)),
    );
    expect(drafts.first['searchResults'], hasLength(2));
    expect(drafts.first['summary'], isEmpty);
  });

  testWidgets('finding nothing is a failure too', (tester) async {
    setup.provider.results = [];
    final context = await openSearchCaller(tester);

    await expectLater(
      setup.build().performSearch(context, 'flutter'),
      throwsA(isA<SearchNothingFoundException>()),
    );
    expect(setup.writer.query, isNull);
  });

  test('names a failure in the app language', () {
    final strings = useLocale('hi');

    expect(
      searchErrorMessage(
        const SearchNothingFoundException(SearchProviderType.google),
      ),
      strings.searchNoResults,
    );
    expect(
      searchErrorMessage(const SummarizationException('The model is missing.')),
      'The model is missing.',
    );
    expect(
      searchErrorMessage(StateError('broken')),
      strings.searchConnectionError,
    );
  });
}
