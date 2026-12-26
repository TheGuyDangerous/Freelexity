import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_provider.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/utils/ttl_cache.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/failures.dart';
import '../helpers/google_fixture.dart';
import '../helpers/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  test('search throws typed setup.errors', () async {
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

  test('getBasicSearchResults turns failures into an empty list', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await setup.build().getBasicSearchResults('flutter'), isEmpty);
    expect(setup.braveRequests, isEmpty, reason: 'no key, no request');

    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.googlePage = fixture('consent.html');
    expect(await setup.build().getBasicSearchResults('flutter'), isEmpty);
    expect(await setup.build().getBasicSearchResults('   '), isEmpty);
  });

  test('an unexpected error gives an empty list too', () async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});
    final service = SearchService(
      httpClient: MockClient((_) => throw StateError('broken')),
      resultCache: TtlCache(ttl: const Duration(minutes: 10)),
      imageCache: TtlCache(ttl: const Duration(minutes: 10)),
    );

    expect(await service.getBasicSearchResults('flutter'), isEmpty);
    expect(await service.searchImages('flutter'), isEmpty);
  });
}
