import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../../models/voice_assistant_models.dart';
import '../../utils/constants.dart';
import '../llm/llm_settings.dart';
import '../llm/summarization_provider.dart';
import '../llm/summarizer.dart';
import '../search_provider.dart';
import '../search_provider_preference.dart';
import '../search_service.dart';
import '../web_scraper_service.dart';
import 'answer_engine.dart';

class SearchAnswerEngine implements AnswerEngine {
  SearchAnswerEngine({
    SearchService? searchService,
    WebScraperService? scraper,
    Summarizer? summarizer,
    LlmSettingsStore? llmSettings,
    this.maxSources = 5,
    this.maxContentLength = 500,
    this.pageTimeout = const Duration(seconds: 6),
  }) : _searchService = searchService ?? SearchService(),
       _scraper = scraper ?? WebScraperService(),
       _summarizer = summarizer ?? Summarizer(),
       _llmSettings = llmSettings ?? LlmSettingsStore();

  final SearchService _searchService;
  final WebScraperService _scraper;
  final Summarizer _summarizer;
  final LlmSettingsStore _llmSettings;

  final int maxSources;

  final int maxContentLength;

  final Duration pageTimeout;

  static String get missingSearchKeyMessage =>
      L10n.current.assistantNeedsSearchKey(AppConstants.appName);

  static String get missingGroqKeyMessage =>
      L10n.current.assistantNeedsGroqKey(AppConstants.appName);

  @override
  Future<List<AnswerSource>> search(String query) async {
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

    final List<Map<String, dynamic>> results;
    try {
      results = await _searchService.search(query);
    } on SearchException catch (e) {
      throw AnswerEngineException(e.userMessage);
    }
    final top = results
        .where((result) => (result['url'] ?? '').toString().isNotEmpty)
        .take(maxSources);
    return Future.wait(
      top.map((result) async {
        final source = AnswerSource.fromSearchResult(result);
        return AnswerSource(
          title: source.title,
          url: source.url,
          snippet: source.snippet,
          content: await _readPage(source.url),
        );
      }),
    );
  }

  @override
  Future<String> summarize(String query, List<AnswerSource> sources) async {
    final content = sources
        .map(
          (source) =>
              source.content.isNotEmpty ? source.content : source.snippet,
        )
        .where((text) => text.isNotEmpty)
        .join(' ');
    try {
      return await _summarizer.summarize(content: content, query: query);
    } on SummarizationException catch (e) {
      throw AnswerEngineException(e.message);
    }
  }

  Future<String> _readPage(String url) async {
    try {
      final text = await _scraper.scrapeContent(url).timeout(pageTimeout);
      if (WebScraperService.isFailure(text)) return '';
      final trimmed = text.replaceAll(RegExp(r'\s+'), ' ').trim();
      return trimmed.length <= maxContentLength
          ? trimmed
          : trimmed.substring(0, maxContentLength);
    } catch (_) {
      return '';
    }
  }
}
