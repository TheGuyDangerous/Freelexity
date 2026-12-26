import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../models/answer_source.dart';
import '../../utils/constants.dart';
import '../llm/llm_settings.dart';
import '../llm/summarization_provider.dart';
import '../llm/summarizer.dart';
import '../search/answer_content.dart';
import '../search/search_exceptions.dart';
import '../search/search_provider.dart';
import '../search/search_service.dart';
import '../search/web_scraper_service.dart';
import 'answer_engine.dart';
import 'page_excerpt.dart';

class SearchAnswerEngine implements AnswerEngine {
  final SearchService _searchService;
  final PageExcerpt _excerpt;
  final Summarizer _summarizer;
  final LlmSettingsStore _llmSettings;
  final int maxSources;

  SearchAnswerEngine({
    SearchService? searchService,
    WebScraperService? scraper,
    Summarizer? summarizer,
    LlmSettingsStore? llmSettings,
    this.maxSources = 5,
    int maxContentLength = 500,
    Duration pageTimeout = const Duration(seconds: 6),
  }) : _searchService = searchService ?? SearchService(),
       _summarizer = summarizer ?? Summarizer(),
       _llmSettings = llmSettings ?? LlmSettingsStore(),
       _excerpt = PageExcerpt(
         scraper ?? WebScraperService(),
         maxLength: maxContentLength,
         timeout: pageTimeout,
       );

  static String get missingGroqKeyMessage =>
      L10n.current.assistantNeedsGroqKey(AppConstants.appName);

  @override
  Future<List<AnswerSource>> search(
    String query, {
    IsCancelled isCancelled = neverCancelled,
  }) async {
    await _checkKeys();
    final List<Map<String, dynamic>> results;
    try {
      results = await _searchService.search(query, isCancelled: isCancelled);
    } on SearchCheckNeededException catch (e) {
      throw AnswerEngineCheckException(e.userMessage);
    } on SearchException catch (e) {
      throw AnswerEngineException(e.userMessage);
    }
    return Future.wait(
      results
          .map(AnswerSource.fromSearchResult)
          .where((source) => source.url.isNotEmpty)
          .take(maxSources)
          .map(_readPage),
    );
  }

  Future<void> _checkKeys() async {
    final prefs = await SharedPreferences.getInstance();
    final groqApiKey = prefs.getString('groqApiKey') ?? '';
    if (groqApiKey.isEmpty && (await _llmSettings.load()).requiresGroqKey) {
      throw AnswerEngineNotConfiguredException(missingGroqKeyMessage);
    }
  }

  Future<AnswerSource> _readPage(AnswerSource source) async =>
      source.isLinkHidden
      ? source
      : source.withContent(await _excerpt.read(source.url));

  @override
  Future<String> summarize(String query, List<AnswerSource> sources) async {
    try {
      return await _summarizer.summarize(
        content: answerContent(sources),
        query: query,
      );
    } on SummarizationException catch (e) {
      throw AnswerEngineException(e.message);
    }
  }
}
