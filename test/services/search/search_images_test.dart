import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/google/google_fixture.dart';
import '../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

  test('Brave images keep the url, websiteName and favicon keys', () async {
    SharedPreferences.setMockInitialValues({'braveApiKey': 'brave-key'});

    final images = await setup.build().searchImages('flutter logo');

    expect(setup.braveRequests.single.path, '/res/v1/images/search');
    expect(images, [
      {
        'url': 'https://imgs.search.brave.com/flutter.png',
        'websiteName': 'flutter.dev',
        'favicon': null,
      },
    ]);
  });

  test('Google users get images scraped from Google Images', () async {
    SharedPreferences.setMockInitialValues({'useGoogleSearch': true});
    setup.googlePage = fixture('image_results.html');

    final images = await setup.build().searchImages('flutter logo');

    expect(setup.googleRequests.single.queryParameters['udm'], '2');
    expect(setup.braveRequests, isEmpty);
    expect(images.map((i) => i['websiteName']), [
      'docs.flutter.dev',
      'wikipedia.org',
      'pub.dev',
    ]);
    expect(images.first.keys.toSet(), {'url', 'websiteName', 'favicon'});
  });

  test('repeated image searches are cached', () async {
    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.googlePage = fixture('image_results.html');
    final service = setup.build();

    await service.searchImages('flutter logo');
    await service.searchImages('Flutter Logo');

    expect(setup.googleRequests, hasLength(1));
  });

  test('failures and a missing key give an empty list', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await setup.build().searchImages('flutter'), isEmpty);
    expect(setup.braveRequests, isEmpty);

    SharedPreferences.setMockInitialValues({'searchProvider': 'google'});
    setup.googlePage = fixture('enable_javascript.html');
    expect(await setup.build().searchImages('flutter'), isEmpty);
    expect(await setup.build().searchImages(' '), isEmpty);
  });
}
