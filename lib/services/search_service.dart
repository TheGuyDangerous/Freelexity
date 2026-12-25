import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/l10n.dart';
import '../services/web_scraper_service.dart';
import '../services/llm/summarization_provider.dart';
import '../services/llm/summarizer.dart';
import '../services/google_search_service.dart';
import '../utils/timeouts.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SearchService {
  SearchService({Summarizer? summarizer})
      : _summarizer = summarizer ?? Summarizer();

  final WebScraperService _webScraperService = WebScraperService();
  final Summarizer _summarizer;
  final GoogleSearchService _googleSearchService = GoogleSearchService();
  int _retryCount = 0;
  static const int _maxRetries = 3;

  // New method to get basic search results without full processing
  // Used for disambiguation purposes
  Future<List<Map<String, dynamic>>> getBasicSearchResults(String query) async {
    if (query.trim().isEmpty) {
      return [];
    }

    final prefs = await SharedPreferences.getInstance();
    final useGoogleSearch = prefs.getBool('useGoogleSearch') ?? false;
    final braveApiKey = prefs.getString('braveApiKey') ?? '';

    if (!useGoogleSearch && braveApiKey.isEmpty) {
      return [];
    }

    try {
      if (useGoogleSearch) {
        try {
          return await _googleSearchService
              .search(query)
              .timeout(searchTimeout);
        } catch (e) {
          debugPrint('Error getting basic search results: $e');
          return [];
        }
      } else {
        final url = Uri.parse(
            'https://api.search.brave.com/res/v1/web/search?q=$query');
        final response = await http.get(
          url,
          headers: {'X-Subscription-Token': braveApiKey},
        ).timeout(searchTimeout);

        if (response.statusCode != 200) {
          return [];
        }

        return _braveResults(response.body);
      }
    } catch (e) {
      debugPrint('Error getting basic search results: $e');
      return [];
    }
  }

  /// Searches, reads the top results and summarizes them.
  ///
  /// On failure the error is shown and null is returned. This method does not
  /// navigate: the caller decides what happens to its own screen. [context]
  /// only tells whether the error is still worth showing.
  Future<Map<String, dynamic>?> performSearch(
      BuildContext context, String query) async {
    if (query.trim().isEmpty) {
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    final useGoogleSearch = prefs.getBool('useGoogleSearch') ?? false;
    final braveApiKey = prefs.getString('braveApiKey') ?? '';

    if (!useGoogleSearch && braveApiKey.isEmpty) {
      _showErrorToast(L10n.current.searchNeedsApiKeys);
      return null;
    }

    try {
      List<Map<String, dynamic>> searchResults;

      if (useGoogleSearch) {
        try {
          searchResults =
              await _googleSearchService.search(query).timeout(searchTimeout);
        } catch (e) {
          if (context.mounted) {
            _showErrorToast(L10n.current.searchGoogleFailed);
          }
          return null;
        }
      } else {
        final url = Uri.parse(
            'https://api.search.brave.com/res/v1/web/search?q=$query');
        final response = await http.get(
          url,
          headers: {'X-Subscription-Token': braveApiKey},
        ).timeout(searchTimeout);

        if (response.statusCode != 200) {
          if (response.statusCode == 429 && _retryCount < _maxRetries) {
            _retryCount++;
            await Future<void>.delayed(
                Duration(seconds: pow(2, _retryCount).toInt()));
            if (!context.mounted) return null;
            return performSearch(context, query);
          }
          if (context.mounted) {
            _showErrorToast(L10n.current.searchFailed);
          }
          return null;
        }

        searchResults = _braveResults(response.body);
      }

      final processedResults = await Future.wait(
        searchResults.take(5).map((result) async {
          try {
            final scrapedContent =
                await _webScraperService.scrapeContent(result['url'] as String);
            // A page that is slow or does not load is answered from what the
            // search provider says about it.
            result['scrapedContent'] = _preprocessContent(
                WebScraperService.isFailure(scrapedContent)
                    ? '${result['description'] ?? ''}'
                        .replaceAll(RegExp('<[^>]*>'), '')
                    : scrapedContent);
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
      final summary =
          await _summarizer.summarize(content: combinedContent, query: query);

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

  /// The `web.results` of a Brave web search response [body]. Throws when
  /// the body has another shape.
  static List<Map<String, dynamic>> _braveResults(String body) {
    final data = json.decode(body) as Map<String, dynamic>;
    final web = data['web'] as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(web['results'] as List<dynamic>);
  }

  String _preprocessContent(String content) {
    final trimmedContent = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    final maxLength = trimmedContent.length < 500 ? trimmedContent.length : 500;
    return trimmedContent.substring(0, maxLength);
  }

  void _showErrorToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        // iOS ignores toastLength; four seconds are enough to read a sentence.
        timeInSecForIosWeb: 4,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0);
  }

  Future<bool> validateBraveApiKey(String apiKey) async {
    final url =
        Uri.parse('https://api.search.brave.com/res/v1/web/search?q=test');
    try {
      final response = await http.get(
        url,
        headers: {'X-Subscription-Token': apiKey},
      ).timeout(searchTimeout);
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error validating Brave API key: $e');
      return false;
    }
  }
}
