import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  test('images wait until the sources have their pictures', () async {
    final google = FakeGoogleBrowser();
    final found = <List<SearchResult>>[];
    final row = {...hiddenRow(1), 'picture': 'https://img.example/1.jpg'};
    google.pages.addAll([
      {...resultsPage(4), 'state': 'loading', 'isListComplete': true},
      {...resultsPage(4), 'state': 'loading', 'isListComplete': true},
      googlePage(results: [row]),
      googlePage(
        results: [
          {'url': 'https://img.example/2.jpg', 'page': 'https://bees.example'},
        ],
      ),
    ]);

    await google.service.search('bees', onFound: found.add);
    await google.service.searchImages('bees');

    expect(found.last.first.picture, 'https://img.example/1.jpg');
    expect(google.opened, hasLength(2));
  });
}
