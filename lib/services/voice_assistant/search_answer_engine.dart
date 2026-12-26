import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../models/answer_source.dart';
import '../../utils/constants.dart';
import '../llm/llm_settings.dart';
import '../llm/summarization_provider.dart';
import '../llm/summarizer.dart';
import '../search/search_exceptions.dart';
import '../search/search_provider_preference.dart';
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

  static String get missingSearchKeyMessage =>
      L10n.current.assistantNeedsSearchKey(AppConstants.appName);

  static String get missingGroqKeyMessage =>
      L10n.current.assistantNeedsGroqKey(AppConstants.appName);

  @override
  Future<List<AnswerSource>> search(String query) async {
    await _checkKeys();
    final List<Map<String, dynamic>> results;
    try {
      results = await _searchService.search(query);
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
    final provider = SearchProviderPreference.read(prefs);
    final braveApiKey = prefs.getString('braveApiKey') ?? '';
    final groqApiKey = prefs.getString('groqApiKey') ?? '';
    if (provider.requiresApiKey && braveApiKey.isEmpty) {
      throw AnswerEngineNotConfiguredException(missingSearchKeyMessage);
    }
    if (groqApiKey.isEmpty && (await _llmSettings.load()).requiresGroqKey) {
      throw AnswerEngineNotConfiguredException(missingGroqKeyMessage);
    }
  }

  Future<AnswerSource> _readPage(AnswerSource source) async => AnswerSource(
    title: source.title,
    url: source.url,
    snippet: source.snippet,
    content: await _excerpt.read(source.url),
  );

  @override
  Future<String> summarize(String query, List<AnswerSource> sources) async {
    final content = sources
        .map(
          (source) => source.content.isEmpty ? source.snippet : source.content,
        )
        .where((text) => text.isNotEmpty)
        .join(' ');
    try {
      return await _summarizer.summarize(content: content, query: query);
    } on SummarizationException catch (e) {
      throw AnswerEngineException(e.message);
    }
  }
}
