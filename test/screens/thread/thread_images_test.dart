import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/search/fake_search_provider.dart';
import '../../helpers/settings/fake_apis.dart';
import '../../helpers/thread/live_thread.dart';
import '../../helpers/thread/thread_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('shows the images Google finds', (tester) async {
    await pumpThreadWithKeys(tester, fakeApis());

    expect(
      shownImages(tester)!.single['url'],
      'https://img.example/jaguar.jpg',
    );
  });

  testWidgets('offers to try again when the image search fails', (
    tester,
  ) async {
    final provider = FakeSearchProvider()
      ..failure = const SearchLayoutException(SearchProviderType.google);
    await pumpThreadWithKeys(
      tester,
      fakeApis(groq: groqReply({'content': 'How fast?'})),
      provider,
    );

    expect(provider.imageQueries, ['jaguar']);
    expect(shownImages(tester), isNull);
    expect(find.text('The images could not be loaded.'), findsOneWidget);

    provider.failure = null;
    await tester.tap(find.text('Try again').first);
    await settleThread(tester);
    expect(shownImages(tester), hasLength(1));
  });
}
