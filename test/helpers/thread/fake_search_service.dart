import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:freelexity/services/search/search_provider.dart';
import 'package:freelexity/services/search/search_service.dart';

class FakeSearchService extends Fake implements SearchService {
  final Map<String, Completer<Map<String, dynamic>?>> _searches = {};

  final List<String> queries = [];

  final List<Completer<List<Map<String, String?>>>> imageSearches = [];

  void answer(String query, {String? model}) => answerWith(query, {
    'query': query,
    'model': model,
    'searchResults': <Map<String, dynamic>>[],
    'summary': 'Answer to $query',
  });

  void answerWith(String query, Map<String, dynamic> answer) =>
      _searches.remove(query)!.complete(answer);

  void failWith(String query, Object error) =>
      _searches.remove(query)!.completeError(error);

  void fail(String query) =>
      failWith(query, const SearchNetworkException(SearchProviderType.google));

  void leaveCheck(String query) => failWith(
    query,
    const SearchCheckLeftException(SearchProviderType.google),
  );

  @override
  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  }) {
    imageSearches.add(Completer());
    return imageSearches.last.future;
  }

  ValueChanged<SearchStage>? onStage;
  ValueChanged<Map<String, dynamic>>? onDraft;

  @override
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
    ValueChanged<Map<String, dynamic>>? onDraft,
  }) {
    queries.add(query);
    this.onStage = onStage;
    this.onDraft = onDraft;
    return (_searches[query] = Completer()).future;
  }
}
