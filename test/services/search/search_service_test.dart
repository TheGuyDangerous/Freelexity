import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SearchServiceSetup();
  });

  test('needs no key and no choice', () async {
    final results = await setup.build().search(' flutter ');

    expect(setup.provider.queries, ['flutter']);
    expect(results.map((r) => r['url']), [
      'https://one.example/a',
      'https://two.example/a',
    ]);
    expect(results.first['description'], 'About one and what it is good for.');
  });

  test('repeated queries skip the network', () async {
    final service = setup.build();

    await service.search('Flutter framework');
    await service.search('  flutter   FRAMEWORK ');

    expect(setup.provider.queries, hasLength(1));
  });

  test('a question from before the restart skips the network', () async {
    await setup.build().search('why is the sky blue');
    await setup.build().search('why is the sky blue');
    expect(setup.provider.queries, hasLength(1));

    await setup.build().search('news today');
    await setup.build().search('news today');
    expect(setup.provider.queries, hasLength(3));
  });

  test('cached results come back as fresh maps', () async {
    final service = setup.build();

    final first = await service.search('flutter');
    first.first['scrapedContent'] = 'added by the caller';
    final second = await service.search('flutter');

    expect(second.first.containsKey('scrapedContent'), isFalse);
  });

  test('an empty answer is not kept', () async {
    setup.provider.results = [];
    final service = setup.build();

    expect(await service.search('flutter'), isEmpty);
    expect(await service.search('flutter'), isEmpty);
    expect(setup.provider.queries, hasLength(2));
  });
}
