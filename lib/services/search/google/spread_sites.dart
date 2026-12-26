import '../../../models/search_result.dart';
import '../../../utils/site_domain.dart';

const int _mostOfOneSite = 2;

List<SearchResult> spreadSites(List<SearchResult> found) {
  final timesSeen = <String, int>{};
  final first = <SearchResult>[];
  final repeated = <SearchResult>[];
  for (final result in found) {
    final site = domainOf(result.site) ?? result.site;
    final times = timesSeen[site] = (timesSeen[site] ?? 0) + 1;
    (times > _mostOfOneSite ? repeated : first).add(result);
  }
  return [...first, ...repeated];
}
