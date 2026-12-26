import '../../../models/search_result.dart';
import '../search_exceptions.dart';
import 'google_page_loader.dart';
import 'google_pages.dart';
import 'parsing/google_links.dart';
import 'parsing/google_search_parser.dart';

const int _maxPages = 2;

Future<void> readGooglePages(
  GooglePageLoader loader,
  String query,
  int maxResults,
  List<SearchResult> results,
  bool Function() isOver,
) async {
  final seen = <String>{};
  for (var page = 0; page < _maxPages && results.length < maxResults; page++) {
    final url = googleSearchUrl(query, {if (page > 0) 'start': '${page * 10}'});
    final GoogleWebPage webPage;
    try {
      webPage = await loader.load(url, parseGoogleWebPage, isOver);
    } on SearchException {
      if (results.isNotEmpty) break;
      rethrow;
    }
    final newResults = webPage.results.where((r) => seen.add(r.url));
    results.addAll(newResults.take(maxResults - results.length));
    if (!webPage.hasNextPage) break;
  }
}
