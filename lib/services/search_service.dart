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

  static const int resultCount = 5;

  final http.Client _httpClient;
  final GoogleSearchService _googleSearchService;
  final WebScraperService _webScraperService;
  final Summarizer _summarizer;
  final TtlCache<String, List<SearchResult>> _resultCache;
  final TtlCache<String, List<ImageResult>> _imageCache;
  final void Function(String message) _showError;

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
    return results.map((result) => result.toMap()).toList();
  }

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
      if (!context.mounted) return null;

      onStage?.call(SearchStage.reading);
      final processedResults = await Future.wait(
        searchResults.take(5).map((result) async {
          try {
            final scrapedContent = await _webScraperService.scrapeContent(
              result['url'] as String,
            );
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
    return '${provider.type.name}|${SearchLanguage.code()}|$count|$normalized';
  }
}
