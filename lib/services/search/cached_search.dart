import 'package:flutter/foundation.dart';

import '../../models/search_result.dart';
import '../../utils/search_times/search_step.dart';
import '../../utils/search_times/search_times.dart';
import '../../utils/ttl_cache.dart';
import 'result_cache.dart';
import 'search_key.dart';
import 'search_provider.dart';

class CachedSearch {
  final SearchProvider provider;
  final TtlCache<String, List<SearchResult>> resultCache;
  final TtlCache<String, List<ImageResult>> imageCache;
  final ResultCache _disk = ResultCache();

  CachedSearch({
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

    void keepPictures(List<SearchResult> found) {
      searchTimes.mark(SearchStep.page);
      if (resultCache.get(key) != null) {
        resultCache.set(key, found);
        _disk.put(key, query, found);
      }
      onFound?.call(found);
    }

    return _load(resultCache, key, () async {
      final kept = await _disk.get(key, query);
      if (kept != null) return kept;
      final found = await provider.search(
        query.trim(),
        maxResults: count,
        isCancelled: isCancelled,
        onFound: keepPictures,
      );
      searchTimes.mark(SearchStep.page);
      await _disk.put(key, query, found);
      final asked = provider.questionsAbout(query.trim());
      await _disk.putQuestions(key, query, asked);
      return found;
    });
  }

  Future<List<String>> questionsAbout(String query, int count) async {
    final asked = provider.questionsAbout(query.trim());
    if (asked.isNotEmpty) return asked;
    return await _disk.questions(_key(query, count), query) ?? const [];
  }

  Future<List<ImageResult>> images(
    String query,
    int count,
    IsCancelled isCancelled,
  ) {
    final key = _key(query, count);

    return _load(imageCache, key, () async {
      final kept = await _disk.images(key, query);
      if (kept != null) return kept;
      final found = await provider.searchImages(
        query.trim(),
        maxResults: count,
        isCancelled: isCancelled,
      );
      await _disk.putImages(key, query, found);
      return found;
    });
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

  String _key(String query, int count) =>
      searchKey(provider.type, query, count);
}
