import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/llm/chosen_model.dart';

void main() {
  setUpAnswerEngine();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      ...chosenModel,
      'braveApiKey': 'brave',
    });
  });

  final failures = <String, SearchException>{
    'Google blocked the request': const SearchBlockedException(
      SearchProviderType.google,
      SearchBlockReason.unsupportedClient,
    ),
    'Brave rejected the key': const SearchInvalidApiKeyException(
      SearchProviderType.brave,
    ),
    'the provider rate-limited us': const SearchRateLimitException(
      SearchProviderType.google,
    ),
    'the phone is offline': const SearchNetworkException(
      SearchProviderType.brave,
    ),
  };

  test('reads the top five results and trims each page', () async {
    search.results = [for (var i = 1; i <= 7; i++) result(i)];
    scraper.pages['https://site1.example/page'] =
        '  Lots   of\n\n text ${'x' * 600}';

    final sources = await engine.search('speed of light');

    expect(search.queries, ['speed of light']);
    expect(sources, hasLength(5));
    expect(scraper.scraped, hasLength(5));
    expect(sources.first.title, 'Result 1');
    expect(sources.first.snippet, 'Snippet 1');
    expect(sources.first.content, startsWith('Lots of text x'));
    expect(sources.first.content.length, 500);
  });

  test('skips results without a url', () async {
    search.results = [
      {'title': 'No link'},
      result(2),
    ];

    final sources = await engine.search('q');

    expect(sources.map((s) => s.title), ['Result 2']);
  });

  failures.forEach((what, error) {
    test('says why when $what', () async {
      search.error = error;

      await expectLater(
        engine.search('q'),
        throwsA(
          isA<AnswerEngineException>().having(
            (e) => e.message,
            'message',
            error.userMessage,
          ),
        ),
      );
      expect(scraper.scraped, isEmpty);
    });
  });
}
