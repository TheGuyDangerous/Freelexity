import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:freelexity/services/search/search_provider.dart';
import 'package:freelexity/services/search/search_service.dart';

class FakeResultSearch extends Fake implements SearchService {
  List<Map<String, dynamic>> results = [];
  SearchException? error;
  final List<String> queries = [];

  @override
  Future<List<Map<String, dynamic>>> search(
    String query, {
    int maxResults = SearchService.resultCount,
    IsCancelled isCancelled = neverCancelled,
    ValueChanged<List<Map<String, dynamic>>>? onFound,
  }) async {
    queries.add(query);
    if (error case final error?) throw error;
    return results;
  }
}

class FakeSummarizer extends Fake implements Summarizer {
  String? content;
  String? query;
  bool isShort = false;

  @override
  Future<void> warmUp({bool isNewQuestion = false}) async {}

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String cutOffAnswer = '',
    bool isShort = false,
    ValueChanged<String>? onText,
    ValueChanged<String>? onModel,
  }) async {
    this.content = content;
    this.query = query;
    this.isShort = isShort;
    return 'A short summary.';
  }
}
