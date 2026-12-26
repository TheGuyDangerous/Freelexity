import '../../../models/search_result.dart';
import 'google_page.dart';
import 'spread_sites.dart';

List<SearchResult> googleSearchResults(GooglePage page, int count) =>
    spreadSites(page.results.map(_searchResult).toList()).take(count).toList();

bool hasEnoughSites(GooglePage page, int wanted) {
  final found = page.results.map(_searchResult).toList();
  return withoutRepeatedSites(found).length >= wanted;
}

SearchResult _searchResult(Map<String, dynamic> row) {
  final url = row['url'] as String;
  final isLinkHidden = row['hidden'] as bool;
  return SearchResult(
    title: row['title'] as String,
    url: url,
    description: row['snippet'] as String,
    site: isLinkHidden
        ? _shownSite((row['site'] as List).cast<String>())
        : hostWithoutWww(url),
    isLinkHidden: isLinkHidden,
    icon: row['icon'] as String?,
    picture: row['picture'] as String?,
    isVideo: row['isVideo'] == true,
    provider: SearchProviderType.google,
  );
}

String _shownSite(List<String> texts) {
  for (final text in texts) {
    final host = hostWithoutWww(text.split(' ').first);
    if (host.isNotEmpty) return host;
  }
  return texts.isEmpty ? '' : texts.first.split(' · ').first;
}

ImageResult googleImageResult(Map<String, dynamic> row) {
  final site = hostWithoutWww(row['page'] as String);
  return ImageResult(
    url: row['url'] as String,
    thumbnail: row['thumbnail'] as String?,
    websiteName: site,
    favicon: faviconFor(site),
  );
}
