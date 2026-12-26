import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  late FakeGoogleBrowser google;
  late List<List<SearchResult>> found;

  setUp(() {
    google = FakeGoogleBrowser();
    found = [];
  });

  Map<String, Object> page(int count, String state, {String? picture}) =>
      googlePage(
        state: state,
        results: [
          for (var i = 1; i <= count; i++)
            {...hiddenRow(i), 'picture': ?picture},
        ],
      );

  test('shows the sources one by one and their pictures later', () async {
    google.pages.addAll([
      page(2, 'loading'),
      page(6, 'loading'),
      page(5, 'complete', picture: 'https://img.example/1.jpg'),
    ]);

    final results = await google.service.search('bees', onFound: found.add);
    expect(results, hasLength(5));
    expect(results.first.picture, isNull);
    expect(found.single, hasLength(2));
    expect(google.timesLeft, 0);

    await pumpEventQueue();
    expect(found.last.first.picture, 'https://img.example/1.jpg');
    expect(google.timesLeft, 1);
  });

  test('the next search does not wait for pictures', () async {
    google.pages.add(page(6, 'loading'));
    await google.service.search('bees', onFound: found.add);
    await google.service.search('wasps', onFound: found.add);

    expect(google.opened, hasLength(2));
    expect(google.timesLeft, 1, reason: 'the first page is closed before');
  });
}
