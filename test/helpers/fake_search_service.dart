import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_service.dart';

/// A search service whose answers the test gives by hand, with [answer] and
/// [fail], in any order.
class FakeSearchService extends Fake implements SearchService {
  final Map<String, Completer<Map<String, dynamic>?>> _searches = {};

  /// Every query that was searched for, in order.
  final List<String> queries = [];

  void answer(String query) => _searches.remove(query)!.complete({
        'query': query,
        'searchResults': <Map<String, dynamic>>[],
        'summary': 'Answer to $query',
      });

  void fail(String query) => _searches.remove(query)!.complete(null);

  @override
  Future<List<Map<String, dynamic>>> getBasicSearchResults(
          String query) async =>
      [];

  @override
  Future<Map<String, dynamic>?> performSearch(
      BuildContext context, String query) {
    queries.add(query);
    return (_searches[query] = Completer()).future;
  }
}
