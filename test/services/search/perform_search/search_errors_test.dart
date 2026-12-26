import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/google/google_fixture.dart';
import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

import 'package:freelexity/services/search/search_exceptions.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  test('search throws typed errors', () async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'brave'});
    await expectLater(
      setup.build().search('flutter'),
      throwsA(isA<SearchMissingApiKeyException>()),
    );

    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.googlePage = fixture('captcha.html');
    setup.googleStatus = 429;
    await expectLater(
      setup.build().search('flutter'),
      blockedBy(SearchBlockReason.captcha),
    );
  });

  testWidgets('an unexpected error ends the search and says so', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});
    final service = SearchService(
      httpClient: MockClient((_) => throw StateError('broken')),
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
      imageCache: TtlCache(ttl: const Duration(minutes: 10)),
      showError: setup.errors.add,
    );
    final context = await openSearchCaller(tester);

    expect(await service.performSearch(context, 'flutter'), isNull);
    expect(setup.errors, [L10n.current.searchConnectionError]);
    expect(await service.searchImages('flutter'), isEmpty);
  });
}
