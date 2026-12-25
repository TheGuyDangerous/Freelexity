import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/google_search_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _resultsPage = '''
<html><body>
  <div class="g">
    <a href="https://www.dart.dev/overview&sa=U&ved=abc"><h3>Dart overview</h3></a>
    <div class="VwiC3b">An approachable language.</div>
    <span class="MUxGbd wuQ4Ob WZ8Tjf">2 days ago</span>
  </div>
  <div class="g">
    <a href="https://flutter.dev/"><h3>Flutter</h3></a>
  </div>
  <div class="g">
    <a href="/search?q=related"><h3>Related searches</h3></a>
  </div>
  <div class="g">
    <a href="https://no-title.example/">No heading here</a>
  </div>
</body></html>
''';

void main() {
  group('GoogleSearchService.search', () {
    /// Runs a search against [page] in fake time, so the pause between
    /// requests does not slow the test down.
    List<Map<String, dynamic>> search(String page) {
      return fakeAsync((async) {
        List<Map<String, dynamic>>? results;
        final client = MockClient((request) async {
          // The image search finds nothing, so no images are added.
          final isImageSearch = request.url.queryParameters['tbm'] == 'isch';
          return http.Response(isImageSearch ? '<html></html>' : page, 200);
        });
        http
            .runWithClient(
              () => GoogleSearchService().search('dart'),
              () => client,
            )
            .then((value) => results = value);
        async.elapse(const Duration(seconds: 10));
        return results!;
      });
    }

    test('reads the title, link, snippet and date of each result', () {
      final results = search(_resultsPage);

      expect(results, hasLength(2));
      expect(results.first, {
        'title': 'Dart overview',
        'url': 'https://www.dart.dev/overview',
        'description': 'An approachable language.',
        'meta': {
          'title': 'Dart overview',
          'description': 'An approachable language.',
          'date': '2 days ago',
        },
        'favicon': 'https://www.google.com/s2/favicons?domain=dart.dev&sz=64',
        'language': 'en',
        'family_friendly': true,
      });
    });

    test('leaves the snippet and date empty when a result has none', () {
      final results = search(_resultsPage);

      expect(results.last['title'], 'Flutter');
      expect(results.last['url'], 'https://flutter.dev/');
      expect(results.last['description'], '');
      expect(results.last['meta'],
          {'title': 'Flutter', 'description': '', 'date': ''});
    });

    test('finds nothing on a page without results', () {
      expect(search('<html><body><p>No results</p></body></html>'), isEmpty);
    });
  });
}
