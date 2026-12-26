import '../../models/search_result.dart';

abstract interface class SearchProvider {
  SearchProviderType get type;

  Future<List<SearchResult>> search(String query, {int maxResults = 5});

  Future<List<ImageResult>> searchImages(String query, {int maxResults = 5});
}
