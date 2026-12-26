import 'package:flutter/widgets.dart';

import '../../models/search_result.dart';
import '../../models/search_stage.dart';
import '../../utils/ttl_cache.dart';
import '../llm/summarizer.dart';
import 'cached_search.dart';
import 'search_answer_builder.dart';
import 'search_exceptions.dart';
import 'search_provider.dart';
import 'shared_search_state.dart';
import 'web_scraper_service.dart';

class SearchService {
  static const int resultCount = 5;

  final CachedSearch _search;
  final SearchAnswerBuilder _answerBuilder;

  SearchService({
    SearchProvider? provider,
    WebScraperService? webScraperService,
    Summarizer? summarizer,
    TtlCache<String, List<SearchResult>>? resultCache,
    TtlCache<String, List<ImageResult>>? imageCache,
  }) : _search = CachedSearch(
         provider: provider ?? sharedGoogleSearch,
         resultCache: resultCache ?? sharedResultCache,
         imageCache: imageCache ?? sharedImageCache,
       ),
       _answerBuilder = SearchAnswerBuilder(
         scraper: webScraperService ?? WebScraperService(),
         summarizer: summarizer ?? Summarizer(),
       );

  Future<List<Map<String, dynamic>>> search(
    String query, {
    int maxResults = resultCount,
    IsCancelled isCancelled = neverCancelled,
    ValueChanged<List<Map<String, dynamic>>>? onFound,
  }) async {
    final results = await _search.results(
      query,
      maxResults,
      isCancelled,
      (found) => onFound?.call(_rows(found)),
    );
    return _rows(results);
  }

  List<Map<String, dynamic>> _rows(List<SearchResult> results) =>
      results.map((result) => result.toMap()).toList();

  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = resultCount,
    IsCancelled isCancelled = neverCancelled,
  }) async {
    if (query.trim().isEmpty) return [];
    final images = await _search.images(query, maxResults, isCancelled);
    return images.map((image) => image.toMap()).toList();
  }

  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
    ValueChanged<Map<String, dynamic>>? onDraft,
  }) async {
    if (query.trim().isEmpty) return null;

    onStage?.call(SearchStage.searching);
    void showSources(List<Map<String, dynamic>> found) =>
        onDraft?.call({'query': query, 'searchResults': found});
    final results = await search(
      query,
      isCancelled: () => !context.mounted,
      onFound: showSources,
    );
    if (!context.mounted) return null;
    if (results.isEmpty) {
      throw const SearchNothingFoundException(SearchProviderType.google);
    }
    showSources(results);
    return _answerBuilder.build(
      query,
      results,
      onStage: onStage,
      onDraft: onDraft,
    );
  }
}
