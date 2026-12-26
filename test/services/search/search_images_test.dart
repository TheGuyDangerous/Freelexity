import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

import '../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() => setup = SearchServiceSetup());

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

  test('failures give an empty list', () async {
    setup.provider.failure = const SearchCheckLeftException(
      SearchProviderType.google,
    );
    expect(await setup.build().searchImages('flutter'), isEmpty);
    expect(await setup.build().searchImages(' '), isEmpty);
    expect(setup.provider.imageQueries, ['flutter']);
  });
}
