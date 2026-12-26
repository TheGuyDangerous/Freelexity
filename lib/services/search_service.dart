import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../utils/ttl_cache.dart';
import 'brave_search_provider.dart';
import 'cached_search.dart';
import 'google_search_service.dart';
import 'llm/summarizer.dart';
import 'search_answer_builder.dart';
import 'search_error.dart';
import 'search_provider.dart';
import 'shared_search_state.dart';
import 'web_scraper_service.dart';

export 'search_answer_builder.dart' show SearchStage;

class SearchService {
  static const int resultCount = 5;

  final CachedSearch _search;
  final SearchAnswerBuilder _answerBuilder;
  final void Function(String message) _showError;

  SearchService({
    http.Client? httpClient,
    GoogleSearchService? googleSearchService,
    WebScraperService? webScraperService,
    Summarizer? summarizer,
    TtlCache<String, List<SearchResult>>? resultCache,
    TtlCache<String, List<ImageResult>>? imageCache,
    this._showError = showSearchErrorToast,
  }) : _search = CachedSearch(
         httpClient: httpClient ?? sharedHttpClient,
         google: googleSearchService ?? sharedGoogleSearch,
         resultCache: resultCache ?? sharedResultCache,
         imageCache: imageCache ?? sharedImageCache,
       ),
       _answerBuilder = SearchAnswerBuilder(
         scraper: webScraperService ?? WebScraperService(),
         summarizer: summarizer ?? Summarizer(),
       );

  Future<bool> validateBraveApiKey(String apiKey) => BraveSearchProvider(
    apiKey: apiKey,
    client: _search.httpClient,
  ).validateApiKey();

  Future<List<Map<String, dynamic>>> search(
    String query, {
    int maxResults = resultCount,
  }) async {
    final results = await _search.results(query, maxResults);
    return results.map((result) => result.toMap()).toList();
  }

  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = resultCount,
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final images = await _search.images(query, maxResults);
      return images.map((image) => image.toMap()).toList();
    } catch (e) {
      debugPrint('Image search failed: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getBasicSearchResults(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      return await search(query);
    } catch (e) {
      debugPrint('Error getting basic search results: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
  }) async {
    if (query.trim().isEmpty) return null;

    try {
      onStage?.call(SearchStage.searching);
      final results = await search(query);
      if (!context.mounted) return null;
      return await _answerBuilder.build(query, results, onStage: onStage);
    } catch (e) {
      debugPrint('Search failed: $e');
      if (context.mounted) _showError(searchErrorMessage(e));
      return null;
    }
  }
}
