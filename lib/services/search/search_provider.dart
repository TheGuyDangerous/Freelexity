import '../../models/search_result.dart';

typedef IsCancelled = bool Function();

bool neverCancelled() => false;

abstract interface class SearchProvider {
  SearchProviderType get type;

  Future<List<SearchResult>> search(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  });

  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  });
}
