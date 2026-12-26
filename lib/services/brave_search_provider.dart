import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;

import '../utils/rate_limiter.dart';
import '../utils/search_language.dart';
import '../utils/timeouts.dart';
import 'search_provider.dart';

/// Results from the Brave Search API, which needs a subscription token.
class BraveSearchProvider implements SearchProvider {
  BraveSearchProvider({
    required this.apiKey,
    http.Client? client,
    Sleep? sleep,
    String Function()? language,
    this.maxRetries = 3,
  }) : _client = client ?? http.Client(),
       _sleep = sleep ?? _realSleep,
       _language = language ?? SearchLanguage.code;

  static const _host = 'api.search.brave.com';

  final String apiKey;
  final http.Client _client;
  final Sleep _sleep;

  /// Brave's `search_lang`: results in the app's language are preferred.
  final String Function() _language;

  /// Attempts before giving up on 429 or network errors.
  final int maxRetries;

  @override
  SearchProviderType get type => SearchProviderType.brave;

  @override
  Future<List<SearchResult>> search(String query, {int maxResults = 5}) async {
    final data = await _getJson('/res/v1/web/search', {
      'q': query,
      'count': '$maxResults',
      'search_lang': _language(),
    });
    final web = data['web'];
    final results = web is Map ? web['results'] : null;
    if (results is! List) return [];

    return results
        .whereType<Map<dynamic, dynamic>>()
        .where((r) => r['url'] is String && (r['url'] as String).isNotEmpty)
        .take(maxResults)
        .map(
          (r) => SearchResult(
            title: _plainText(r['title']),
            url: r['url'] as String,
            description: _plainText(r['description']),
            date: r['age'] is String ? r['age'] as String : null,
            provider: type,
          ),
        )
        .toList();
  }

  @override
  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
  }) async {
    final data = await _getJson('/res/v1/images/search', {
      'q': query,
      'count': '$maxResults',
      'search_lang': _language(),
    });
    final results = data['results'];
    if (results is! List) return [];

    final images = <ImageResult>[];
    for (final result in results.whereType<Map<dynamic, dynamic>>()) {
      final thumbnail = result['thumbnail'];
      final url = thumbnail is Map ? thumbnail['src'] : null;
      if (url is! String || url.isEmpty) continue;

      final metaUrl = result['meta_url'];
      final favicon =
          result['favicon'] ?? (metaUrl is Map ? metaUrl['favicon'] : null);
      images.add(
        ImageResult(
          url: url,
          websiteName: result['source'] is String
              ? result['source'] as String
              : null,
          favicon: favicon is String ? favicon : null,
        ),
      );
      if (images.length >= maxResults) break;
    }
    return images;
  }

  /// Whether Brave accepts [apiKey]. Never throws.
  Future<bool> validateApiKey() async {
    try {
      await _getJson('/res/v1/web/search', {'q': 'test', 'count': '1'});
      return true;
    } on SearchException {
      return false;
    }
  }

  Future<Map<String, dynamic>> _getJson(
    String path,
    Map<String, String> query,
  ) async {
    if (apiKey.trim().isEmpty) throw SearchMissingApiKeyException(type);
    try {
      return await withTimeLimit(
        searchTimeout,
        (isOver) => _request(Uri.https(_host, path, query), isOver),
      );
    } on TimeoutException catch (e) {
      throw SearchNetworkException(type, e);
    }
  }

  /// Retries 429 and network errors, until [isOver].
  Future<Map<String, dynamic>> _request(Uri url, bool Function() isOver) async {
    for (var attempt = 1; ; attempt++) {
      if (isOver()) throw SearchNetworkException(type);
      final http.Response response;
      try {
        response = await _client.get(
          url,
          headers: {
            'Accept': 'application/json',
            'X-Subscription-Token': apiKey.trim(),
          },
        );
      } on Exception catch (e) {
        if (attempt >= maxRetries) throw SearchNetworkException(type, e);
        await _backoff(attempt);
        continue;
      }

      final status = response.statusCode;
      if (status == 200) return _decode(response);
      if (status == 429) {
        if (attempt >= maxRetries) throw SearchRateLimitException(type);
        await _backoff(attempt);
        continue;
      }
      if (status == 401 ||
          status == 403 ||
          (status == 422 && response.body.contains('SUBSCRIPTION_TOKEN'))) {
        throw SearchInvalidApiKeyException(type, statusCode: status);
      }
      throw SearchHttpException(type, status);
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic>) return data;
    } on FormatException catch (e) {
      throw SearchResponseException(type, e);
    }
    throw SearchResponseException(type);
  }

  Future<void> _backoff(int attempt) =>
      _sleep(Duration(seconds: pow(2, attempt).toInt()));
}

/// Brave titles and descriptions contain markup such as `<strong>`; the
/// rest of the app expects plain text, as Google results already are.
String _plainText(Object? value) {
  if (value is! String || value.isEmpty) return '';
  final text = html_parser.parseFragment(value).text ?? '';
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

Future<void> _realSleep(Duration duration) => Future<void>.delayed(duration);
