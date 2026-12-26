import 'package:html/dom.dart';

import '../../../../models/search_result.dart';
import 'google_dom.dart';
import 'google_links.dart';
import 'google_snippet.dart';

const String _nonOrganicSelector =
    '#tads, #tadsb, #bottomads, [data-text-ad], '
    '.related-question-pair, [jsname="yEVEwb"]';

const Set<String> _resultContainerClasses = {
  'tF2Cxc',
  'g',
  'N54PNb',
  'Gx5Zad',
  'MjjYud',
};

List<SearchResult> readGoogleWebResults(Document document, int maxResults) {
  final root = resultsRoot(document);
  if (root == null) return [];

  for (final block in root.querySelectorAll(_nonOrganicSelector)) {
    block.remove();
  }

  final results = <SearchResult>[];
  final seen = <String>{};
  for (final heading in root.querySelectorAll('a h3')) {
    if (results.length >= maxResults) break;

    final anchor = closest(heading, isLink);
    final url = resolveGoogleLink(anchor?.attributes['href']);
    if (anchor == null || url == null || !seen.add(_dedupeKey(url))) continue;

    final title = cleanText(heading.text);
    if (title.isEmpty) continue;

    final snippet = readGoogleSnippet(_containerOf(anchor), anchor);
    results.add(
      SearchResult(
        title: title,
        url: url,
        description: snippet.description,
        date: snippet.date,
        provider: SearchProviderType.google,
      ),
    );
  }
  return results;
}

bool hasNextPage(Document document) =>
    document.querySelector('a#pnnext, a[aria-label="Next page"]') != null;

Element _containerOf(Element anchor) =>
    closest(anchor, (e) => e.classes.any(_resultContainerClasses.contains)) ??
    anchor.parent ??
    anchor;

String _dedupeKey(String url) {
  var key = url.split('#').first;
  while (key.endsWith('/')) {
    key = key.substring(0, key.length - 1);
  }
  return key.toLowerCase();
}
