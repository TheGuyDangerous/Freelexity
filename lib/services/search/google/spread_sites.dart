import '../../../models/search_result.dart';
import '../../../utils/site_domain.dart';

const int _mostOfOneSite = 2;

List<SearchResult> spreadSites(List<SearchResult> found) {
  final first = withoutRepeatedSites(found);
  return [...first, ...found.where((result) => !first.contains(result))];
}

List<SearchResult> withoutRepeatedSites(List<SearchResult> found) {
  final timesSeen = <String, int>{};
  final kept = <SearchResult>[];
  for (final result in found) {
    final site = domainOf(result.site) ?? result.site;
    final times = timesSeen[site] = (timesSeen[site] ?? 0) + 1;
    if (times <= _mostOfOneSite) kept.add(result);
  }
  return kept;
}
