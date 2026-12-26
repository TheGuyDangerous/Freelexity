import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_result.dart';
import '../../utils/search_language.dart';
import '../../utils/ttl_cache.dart';
import 'brave/brave_search_provider.dart';
import 'google/google_search_service.dart';
import 'search_provider.dart';
import 'search_provider_preference.dart';

class CachedSearch {
  final http.Client httpClient;
  final GoogleSearchService google;
  final TtlCache<String, List<SearchResult>> resultCache;
  final TtlCache<String, List<ImageResult>> imageCache;

  const CachedSearch({
    required this.httpClient,
    required this.google,
    required this.resultCache,
    required this.imageCache,
  });

  Future<SearchProvider> currentProvider() async {
    final prefs = await SharedPreferences.getInstance();
    final type = await SearchProviderPreference.migrate(prefs);
    if (type == SearchProviderType.google) return google;
    return BraveSearchProvider(
      apiKey: prefs.getString('braveApiKey') ?? '',
      client: httpClient,
    );
  }

  Future<List<SearchResult>> results(String query, int count) async {
    final provider = await currentProvider();
    return _load(
      resultCache,
      _key(provider, query, count),
      () => provider.search(query.trim(), maxResults: count),
    );
  }

  Future<List<ImageResult>> images(String query, int count) async {
    final provider = await currentProvider();
    return _load(
      imageCache,
      _key(provider, query, count),
      () => provider.searchImages(query.trim(), maxResults: count),
    );
  }

  Future<List<T>> _load<T>(
    TtlCache<String, List<T>> cache,
    String key,
    Future<List<T>> Function() search,
  ) async {
    final cached = cache.get(key);
    if (cached != null) return cached;

    final found = await search();
    if (found.isNotEmpty) cache.set(key, found);
    return found;
  }

  String _key(SearchProvider provider, String query, int count) {
    final text = query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return '${provider.type.name}|${SearchLanguage.code()}|$count|$text';
  }
}
