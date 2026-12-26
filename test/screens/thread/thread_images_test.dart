import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/app/plugin_mocks.dart';
import '../../helpers/search/fake_search_provider.dart';
import '../../helpers/thread/thread_page.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockTtsChannel();
  });

  testWidgets('shows the images Google finds', (tester) async {
    await pumpThreadWithImages(tester, FakeSearchProvider());

    expect(
      shownImages(tester)!.single['url'],
      'https://img.example/jaguar.jpg',
    );
  });

  testWidgets('shows no images when the search fails', (tester) async {
    final provider = FakeSearchProvider()
      ..failure = const SearchLayoutException(SearchProviderType.google);
    await pumpThreadWithImages(tester, provider);

    expect(provider.imageQueries, ['jaguar']);
    expect(shownImages(tester), isEmpty);
  });
}
