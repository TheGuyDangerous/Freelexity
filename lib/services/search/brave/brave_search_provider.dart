import 'package:http/http.dart' as http;

import '../../../utils/rate_limiter.dart';
import '../../../utils/search_language.dart';
import 'brave_api.dart';
import 'brave_results.dart';
import '../search_provider.dart';
import '../../../models/search_result.dart';
import '../search_exceptions.dart';

class BraveSearchProvider implements SearchProvider {
  final BraveApi _api;

  BraveSearchProvider({
    required String apiKey,
    http.Client? client,
    Sleep? sleep,
  }) : _api = BraveApi(
         apiKey: apiKey,
         client: client ?? http.Client(),
         sleep: sleep ?? Future<void>.delayed,
       );

  @override
  SearchProviderType get type => SearchProviderType.brave;

  @override
  Future<List<SearchResult>> search(String query, {int maxResults = 5}) async {
    final data = await _api.getJson('/res/v1/web/search', {
      'q': query,
      'count': '$maxResults',
      'search_lang': SearchLanguage.code(),
    });
    return readBraveResults(data, maxResults);
  }

  @override
  Future<List<ImageResult>> searchImages(
    String query, {
    int maxResults = 5,
  }) async {
    final data = await _api.getJson('/res/v1/images/search', {
      'q': query,
      'count': '$maxResults',
      'search_lang': SearchLanguage.code(),
    });
    return readBraveImages(data, maxResults);
  }

  Future<bool> validateApiKey() async {
    try {
      await _api.getJson('/res/v1/web/search', {'q': 'test', 'count': '1'});
      return true;
    } on SearchException {
      return false;
    }
  }
}
