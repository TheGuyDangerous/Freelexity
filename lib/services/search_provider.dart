import '../models/search_result.dart';

export '../models/search_result.dart';
export 'search_exceptions.dart';

abstract interface class SearchProvider {
  SearchProviderType get type;

  Future<List<SearchResult>> search(String query, {int maxResults = 5});

  Future<List<ImageResult>> searchImages(String query, {int maxResults = 5});
}
