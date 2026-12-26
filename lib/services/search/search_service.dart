import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../l10n/l10n.dart';
import '../../models/search_result.dart';
import '../../utils/answer_timing.dart';
import '../../utils/ttl_cache.dart';
import '../llm/on_device/model_writer.dart';
import '../llm/summarizer.dart';
import 'cached_search.dart';
import 'direct/needs_no_search.dart';
import 'search_answer_builder.dart';
import 'search_error.dart';
import 'search_exceptions.dart';
import 'search_provider.dart';
import 'shared_search_state.dart';
import 'web_scraper_service.dart';

class SearchService {
  static const int resultCount = 5;

  final CachedSearch _search;
  final SearchAnswerBuilder _answerBuilder;
  final void Function(String message) _showError;

  SearchService({
    SearchProvider? provider,
    WebScraperService? webScraperService,
    Summarizer? summarizer,
    TtlCache<String, List<SearchResult>>? resultCache,
    TtlCache<String, List<ImageResult>>? imageCache,
    this._showError = showSearchErrorToast,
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
  }) async {
    final results = await _search.results(query, maxResults, isCancelled);
    return results.map((result) => result.toMap()).toList();
  }

  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = resultCount,
    IsCancelled isCancelled = neverCancelled,
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final images = await _search.images(query, maxResults, isCancelled);
      return images.map((image) => image.toMap()).toList();
    } catch (e) {
      debugPrint('Image search failed: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
    ValueChanged<Map<String, dynamic>>? onDraft,
  }) async {
    if (query.trim().isEmpty) return null;
    final timing = AnswerTiming();
    try {
      unawaited(_answerBuilder.summarizer.warmUp(isNewQuestion: true));
      if (needsNoSearch(query)) return await _answerBuilder.chat(query);
      onStage?.call(SearchStage.searching);
      final results = await search(query, isCancelled: () => !context.mounted);
      if (!context.mounted) return null;
      if (results.isEmpty) {
        _showError(L10n.current.searchNoResults);
        return null;
      }
      return await _answerBuilder.build(
        query,
        results,
        timing: timing,
        onStage: onStage,
        onDraft: onDraft,
      );
    } catch (e) {
      if (e is SearchCheckLeftException) rethrow;
      if (e is AnswerStoppedException) return null;
      debugPrint('Search failed: $e');
      if (context.mounted) _showError(searchErrorMessage(e));
      return null;
    }
  }
}
