import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/search/search_caller_page.dart';
import '../../../helpers/search/search_service_setup.dart';

void main() {
  late SearchServiceSetup setup;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    setup = SearchServiceSetup();
  });

  test('images survive a restart', () async {
    final images = await setup.build().searchImages('jaguar');

    expect(await setup.build().searchImages('jaguar'), images);
    expect(setup.provider.imageQueries, hasLength(1));
  });

  test('images of news are searched again', () async {
    await setup.build().searchImages('news today');
    await setup.build().searchImages('news today');

    expect(setup.provider.imageQueries, hasLength(2));
  });

  testWidgets('what people also ask survives a restart', (tester) async {
    final context = await openSearchCaller(tester);
    setup.provider.questions = ['Is it fast?', 'Is it big?'];
    await searchFromCaller(tester, setup.build(), context);
    setup.provider.questions = [];

    final answer = await searchFromCaller(tester, setup.build(), context);

    expect(answer!['relatedQuestions'], ['Is it fast?', 'Is it big?']);
    expect(setup.provider.queries, hasLength(1));
  });
}
