import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_service.dart';

class FakeSearchService extends Fake implements SearchService {
  final Map<String, Completer<Map<String, dynamic>?>> _searches = {};

  final List<String> queries = [];

  final List<Completer<List<Map<String, String?>>>> imageSearches = [];

  void answer(String query) => _searches.remove(query)!.complete({
    'query': query,
    'searchResults': <Map<String, dynamic>>[],
    'summary': 'Answer to $query',
  });

  void fail(String query) => _searches.remove(query)!.complete(null);

  @override
  Future<List<Map<String, dynamic>>> getBasicSearchResults(
    String query,
  ) async => [];

  @override
  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = 5,
  }) {
    imageSearches.add(Completer());
    return imageSearches.last.future;
  }

  ValueChanged<SearchStage>? onStage;

  @override
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
  }) {
    queries.add(query);
    this.onStage = onStage;
    return (_searches[query] = Completer()).future;
  }
}
