import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  test('uses Brave by default with the saved key', () async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});

    final results = await setup.build().search('flutter');

    expect(setup.braveRequests, hasLength(1));
    expect(setup.googleRequests, isEmpty);
    expect(results.map((r) => r['url']), [
      'https://flutter.dev/',
      'https://dart.dev/',
    ]);
    expect(results.first['description'], 'Build apps.');
    expect(results.first['provider'], 'brave');
  });

  test('existing useGoogleSearch users get Google and are migrated', () async {
    SharedPreferences.setMockInitialValues({'useGoogleSearch': true});

    final results = await setup.build().search('flutter framework');

    expect(setup.googleRequests, hasLength(1));
    expect(setup.braveRequests, isEmpty);
    expect(results, hasLength(SearchService.resultCount));
    expect(results.first['provider'], 'google');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('searchProvider'), 'google');
  });

  test('both providers return the same result shape', () async {
    SharedPreferences.setMockInitialValues({
      'searchProvider': 'brave',
      'braveApiKey': 'brave-key',
    });
    final service = setup.build();
    final brave = await service.search('flutter');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('searchProvider', 'google');
    final google = await service.search('flutter');

    expect(brave.first.keys.toSet(), google.first.keys.toSet());
    expect(google.first.keys.toSet(), {
      'title',
      'url',
      'description',
      'date',
      'favicon',
      'provider',
    });
  });

  test('validateBraveApiKey uses the injected client', () async {
    expect(await setup.build().validateBraveApiKey('brave-key'), isTrue);
    expect(setup.braveRequests.single.queryParameters['q'], 'test');
  });
}
