import 'package:flutter/foundation.dart';

import '../../models/search_result.dart';
import '../../utils/search_language.dart';
import '../../utils/ttl_cache.dart';
import 'search_provider.dart';

class CachedSearch {
  final SearchProvider provider;
  final TtlCache<String, List<SearchResult>> resultCache;
  final TtlCache<String, List<ImageResult>> imageCache;

  const CachedSearch({
    required this.provider,
    required this.resultCache,
    required this.imageCache,
  });

  Future<List<SearchResult>> results(
    String query,
    int count,
    IsCancelled isCancelled,
    ValueChanged<List<SearchResult>>? onFound,
  ) {
    final key = _key(query, count);
    return _load(
      resultCache,
      key,
      () => provider.search(
        query.trim(),
        maxResults: count,
        isCancelled: isCancelled,
        onFound: (found) {
          if (resultCache.get(key) != null) resultCache.set(key, found);
          onFound?.call(found);
        },
      ),
    );
  }

  Future<List<ImageResult>> images(
    String query,
    int count,
    IsCancelled isCancelled,
  ) => _load(
    imageCache,
    _key(query, count),
    () => provider.searchImages(
      query.trim(),
      maxResults: count,
      isCancelled: isCancelled,
    ),
  );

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

  String _key(String query, int count) {
    final text = query.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    return '${provider.type.name}|${SearchLanguage.code()}|$count|$text';
  }
}
