import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import '../services/web_scraper_service.dart';
import '../services/llm/summarization_provider.dart';
import '../services/llm/summarizer.dart';
import '../services/google_search_service.dart';
import '../utils/search_language.dart';
import '../utils/ttl_cache.dart';
import 'brave_search_provider.dart';
import 'search_provider.dart';
import 'search_provider_preference.dart';

import 'package:fluttertoast/fluttertoast.dart';

/// The steps of [SearchService.performSearch], for a loading screen.
enum SearchStage { searching, reading, summarizing }

class SearchService {
  SearchService({
    http.Client? httpClient,
    GoogleSearchService? googleSearchService,
    WebScraperService? webScraperService,
    Summarizer? summarizer,
    TtlCache<String, List<SearchResult>>? resultCache,
    TtlCache<String, List<ImageResult>>? imageCache,
    void Function(String message)? showError,
  }) : _httpClient = httpClient ?? _sharedHttpClient,
       _googleSearchService = googleSearchService ?? _sharedGoogleSearch,
       _webScraperService = webScraperService ?? WebScraperService(),
       _summarizer = summarizer ?? Summarizer(),
       _resultCache = resultCache ?? _sharedResultCache,
       _imageCache = imageCache ?? _sharedImageCache,
       _showError = showError ?? _showToast;

  // Screens create their own SearchService, so the Google rate limit and
  // the caches are shared app-wide rather than per instance.
  static final http.Client _sharedHttpClient = http.Client();
  static final GoogleSearchService _sharedGoogleSearch = GoogleSearchService(
    client: _sharedHttpClient,
  );
  static final TtlCache<String, List<SearchResult>> _sharedResultCache =
      TtlCache(ttl: const Duration(minutes: 10), maxEntries: 30);
  static final TtlCache<String, List<ImageResult>> _sharedImageCache = TtlCache(
    ttl: const Duration(minutes: 10),
    maxEntries: 30,
  );

  /// Results fetched per search; the answer is built from these.
  static const int resultCount = 5;

  final http.Client _httpClient;
  final GoogleSearchService _googleSearchService;
  final WebScraperService _webScraperService;
  final Summarizer _summarizer;
  final TtlCache<String, List<SearchResult>> _resultCache;
  final TtlCache<String, List<ImageResult>> _imageCache;
  final void Function(String message) _showError;

  /// The provider chosen in Settings (migrating the old Google toggle).
  Future<SearchProvider> currentProvider() async {
    final prefs = await SharedPreferences.getInstance();
    final type = await SearchProviderPreference.migrate(prefs);
    return switch (type) {
      SearchProviderType.google => _googleSearchService,
      SearchProviderType.brave => BraveSearchProvider(
        apiKey: prefs.getString('braveApiKey') ?? '',
        client: _httpClient,
      ),
    };
  }

  /// Web results from the current provider, as maps with the same keys for
  /// every provider (see [SearchResult.toMap]). Repeated queries within a
  /// few minutes are answered from a cache.
  ///
  /// Throws a [SearchException] with a user-facing message on failure.
  Future<List<Map<String, dynamic>>> search(
    String query, {
    int maxResults = resultCount,
  }) async {
    final provider = await currentProvider();
    final key = _cacheKey(provider, query, maxResults);
    var results = _resultCache.get(key);
    if (results == null) {
      results = await provider.search(query.trim(), maxResults: maxResults);
      if (results.isNotEmpty) _resultCache.set(key, results);
    }
    // Fresh maps every time: callers add keys such as scrapedContent.
    return results.map((result) => result.toMap()).toList();
  }

  /// Image results from the current provider, or an empty list when the
  /// provider fails (images are optional).
  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = resultCount,
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final provider = await currentProvider();
      final key = _cacheKey(provider, query, maxResults);
      var images = _imageCache.get(key);
      if (images == null) {
        images = await provider.searchImages(
          query.trim(),
          maxResults: maxResults,
        );
        if (images.isNotEmpty) _imageCache.set(key, images);
      }
      return images.map((image) => image.toMap()).toList();
    } catch (e) {
      debugPrint('Image search failed: $e');
      return [];
    }
  }

  // New method to get basic search results without full processing
  // Used for disambiguation purposes
  Future<List<Map<String, dynamic>>> getBasicSearchResults(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    try {
      return await search(query);
    } catch (e) {
      debugPrint('Error getting basic search results: $e');
      return [];
    }
  }

  /// Searches, reads the top results and summarizes them.
  ///
  /// On failure the error is shown and null is returned. This method does not
  /// navigate: the caller decides what happens to its own screen. [context]
  /// only tells whether the error is still worth showing. [onStage] hears
  /// when each step starts.
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
  }) async {
    if (query.trim().isEmpty) {
      return null;
    }

    try {
      onStage?.call(SearchStage.searching);
      final List<Map<String, dynamic>> searchResults;
      try {
        searchResults = await search(query);
      } on SearchException catch (e) {
        debugPrint('Search failed: $e');
        if (context.mounted) {
          _showErrorToast(e.userMessage);
        }
        return null;
      }
      // The user left while the search was running or waiting to try again:
      // do not load the pages and pay for a summary that nobody will see.
      if (!context.mounted) return null;

      onStage?.call(SearchStage.reading);
      final processedResults = await Future.wait(
        searchResults.take(5).map((result) async {
          try {
            final scrapedContent = await _webScraperService.scrapeContent(
              result['url'] as String,
            );
            // A page that is slow or does not load is answered from what the
            // search provider says about it.
            result['scrapedContent'] = _preprocessContent(
              WebScraperService.isFailure(scrapedContent)
                  ? '${result['description'] ?? ''}'
                  : scrapedContent,
            );
            return result;
          } catch (e) {
            debugPrint('Error processing content for ${result['url']}: $e');
            return result;
          }
        }),
      );

      final combinedContent = processedResults
          .map((result) => result['scrapedContent'] ?? '')
          .join(' ');

      // The provider picked in settings: Groq, a local server or an
      // on-device model. Only Groq needs a Groq key.
      onStage?.call(SearchStage.summarizing);
      final summary = await _summarizer.summarize(
        content: combinedContent,
        query: query,
      );

      return {
        'query': query,
        'searchResults': processedResults,
        'summary': summary,
      };
    } on SummarizationException catch (e) {
      if (context.mounted) {
        _showErrorToast(e.message);
      }
      return null;
    } catch (e) {
      if (context.mounted) {
        _showErrorToast(L10n.current.searchConnectionError);
      }
      return null;
    }
  }

  String _preprocessContent(String content) {
    final trimmedContent = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    final maxLength = trimmedContent.length < 500 ? trimmedContent.length : 500;
    return trimmedContent.substring(0, maxLength);
  }

  void _showErrorToast(String message) => _showError(message);

  static void _showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      // iOS ignores toastLength; four seconds are enough to read a sentence.
      timeInSecForIosWeb: 4,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  Future<bool> validateBraveApiKey(String apiKey) {
    return BraveSearchProvider(
      apiKey: apiKey,
      client: _httpClient,
    ).validateApiKey();
  }

  static String _cacheKey(SearchProvider provider, String query, int count) {
    final normalized = query.trim().toLowerCase().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    // Results lean towards the app's language, so they are kept per language.
    return '${provider.type.name}|${SearchLanguage.code()}|$count|$normalized';
  }
}
