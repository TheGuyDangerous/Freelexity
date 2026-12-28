import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SearchServiceSetup();
  });

  test('images keep the url, websiteName and favicon keys', () async {
    final images = await setup.build().searchImages('flutter logo');

    expect(images, [
      {
        'url': 'https://img.example/jaguar.jpg',
        'websiteName': 'img',
        'favicon': null,
      },
    ]);
  });

  test('repeated image searches are cached', () async {
    final service = setup.build();

    await service.searchImages('flutter logo');
    await service.searchImages('Flutter Logo');

    expect(setup.provider.imageQueries, hasLength(1));
  });

  test('nothing is asked for an empty question', () async {
    expect(await setup.build().searchImages(' '), isEmpty);
    expect(setup.provider.imageQueries, isEmpty);
  });
}
