import '../../../models/search_result.dart';
import '../search_exceptions.dart';

abstract class GooglePage {
  final SearchBlockReason? blockReason;

  const GooglePage({this.blockReason});
}

class GoogleWebPage extends GooglePage {
  final List<SearchResult> results;
  final bool hasNextPage;

  const GoogleWebPage({
    required this.results,
    required this.hasNextPage,
    super.blockReason,
  });
}

class GoogleImagePage extends GooglePage {
  final List<ImageResult> results;

  const GoogleImagePage({required this.results, super.blockReason});
}
