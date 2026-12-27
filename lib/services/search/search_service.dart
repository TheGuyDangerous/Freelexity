import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../models/search_result.dart';
import '../../models/search_stage.dart';
import '../../utils/search_times/search_times.dart';
import '../../utils/ttl_cache.dart';
import '../llm/on_device/model_writer.dart';
import '../llm/summarizer.dart';
import 'cached_search.dart';
import 'direct/needs_no_search.dart';
import 'search_answer_builder.dart';
import 'search_exceptions.dart';
import 'search_provider.dart';
import 'shared_search_state.dart';
import 'web_scraper_service.dart';

class SearchService {
  static const int resultCount = 10;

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
    IsCancelled isCancelled = neverCancelled,
    ValueChanged<List<Map<String, dynamic>>>? onFound,
  }) async {
    List<Map<String, dynamic>> rows(List<SearchResult> results) =>
        results.map((result) => result.toMap()).toList();

    void showFound(List<SearchResult> found) => onFound?.call(rows(found));
    return rows(
      await _search.results(query, resultCount, isCancelled, showFound),
    );
  }

  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = 5,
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
    searchTimes.start();
    unawaited(_answerBuilder.summarizer.warmUp(isNewQuestion: true));
    try {
      if (needsNoSearch(query)) return await _answerBuilder.chat(query);
      onStage?.call(SearchStage.searching);
      final results = await search(
        query,
        isCancelled: () => !context.mounted,
        onFound: (found) =>
            onDraft?.call({'query': query, 'searchResults': found}),
      );
      if (!context.mounted) return null;
      if (results.isEmpty) {
        throw const SearchNothingFoundException(SearchProviderType.google);
      }
      return await _answerBuilder.build(
        query,
        results,
        questions: await _search.questionsAbout(query, resultCount),
        onStage: onStage,
        onDraft: onDraft,
      );
    } on AnswerStoppedException {
      return null;
    }
  }
}
