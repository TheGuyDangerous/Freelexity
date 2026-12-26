import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/google/google_fixture.dart';
import '../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  test('repeated queries skip the network', () async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    final service = setup.build();

    await service.search('Flutter framework');
    await service.search('  flutter   FRAMEWORK ');

    expect(setup.googleRequests, hasLength(1));
  });

  test('cached results come back as fresh maps', () async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});
    final service = setup.build();

    final first = await service.search('flutter');
    first.first['scrapedContent'] = 'added by the caller';
    final second = await service.search('flutter');

    expect(setup.braveRequests, hasLength(1));
    expect(second.first.containsKey('scrapedContent'), isFalse);
  });

  test('the cache is per provider and skips empty results', () async {
    SharedPreferences.setMockInitialValues({
      'searchProvider': 'google',
      'braveApiKey': 'brave-key',
    });
    setup.googlePage = fixture('no_results.html');
    final service = setup.build();

    expect(await service.search('flutter'), isEmpty);
    expect(await service.search('flutter'), isEmpty);
    expect(setup.googleRequests, hasLength(2));

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('searchProvider', 'brave');
    expect(await service.search('flutter'), hasLength(2));
    expect(setup.braveRequests, hasLength(1));
  });
}
