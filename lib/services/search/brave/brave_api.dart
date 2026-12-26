import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../utils/rate_limiter.dart';
import '../../../utils/timeouts.dart';
import '../../../models/search_result.dart';
import '../search_exceptions.dart';

class BraveApi {
  static const String _host = 'api.search.brave.com';
  static const SearchProviderType _brave = SearchProviderType.brave;
  static const int _maxRetries = 3;

  final String apiKey;
  final http.Client client;
  final Sleep sleep;

  const BraveApi({
    required this.apiKey,
    required this.client,
    required this.sleep,
  });

  Future<Map<String, dynamic>> getJson(
    String path,
    Map<String, String> query,
  ) async {
    if (apiKey.trim().isEmpty) throw const SearchMissingApiKeyException(_brave);
    try {
      return await withTimeLimit(
        searchTimeout,
        (isOver) => _request(Uri.https(_host, path, query), isOver),
      );
    } on TimeoutException catch (e) {
      throw SearchNetworkException(_brave, e);
    }
  }

  Future<Map<String, dynamic>> _request(Uri url, bool Function() isOver) async {
    for (var attempt = 1; ; attempt++) {
      if (isOver()) throw const SearchNetworkException(_brave);
      final http.Response response;
      try {
        response = await client.get(
          url,
          headers: {
            'Accept': 'application/json',
            'X-Subscription-Token': apiKey.trim(),
          },
        );
      } on Exception catch (e) {
        if (attempt >= _maxRetries) throw SearchNetworkException(_brave, e);
        await sleep(retryDelay(attempt));
        continue;
      }

      final status = response.statusCode;
      if (status == 200) return _decode(response);
      final canRetry = status == 429 || status >= 500;
      if (!canRetry || attempt >= _maxRetries) throw _errorFor(response);
      await sleep(retryDelay(attempt));
    }
  }

  SearchException _errorFor(http.Response response) {
    final status = response.statusCode;
    if (status == 429) return const SearchRateLimitException(_brave);
    final badKey =
        status == 401 ||
        status == 403 ||
        (status == 422 && response.body.contains('SUBSCRIPTION_TOKEN'));
    if (badKey) return SearchInvalidApiKeyException(_brave, statusCode: status);
    return SearchHttpException(_brave, status);
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic>) return data;
    } on FormatException catch (e) {
      throw SearchResponseException(_brave, e);
    }
    throw const SearchResponseException(_brave);
  }
}
