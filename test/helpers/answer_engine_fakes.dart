import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:freelexity/services/search_exceptions.dart';

class FakeSearchService extends Fake implements SearchService {
  List<Map<String, dynamic>> results = [];
  SearchException? error;
  final List<String> queries = [];

  @override
  Future<List<Map<String, dynamic>>> search(
    String query, {
    int maxResults = SearchService.resultCount,
  }) async {
    queries.add(query);
    if (error case final error?) throw error;
    return results;
  }
}

class FakeScraper extends Fake implements WebScraperService {
  final Map<String, String> pages = {};
  final List<String> scraped = [];

  final Set<String> stalled = {};

  @override
  Future<String> scrapeContent(String url) async {
    scraped.add(url);
    if (stalled.contains(url)) return Completer<String>().future;
    return pages[url] ?? 'Failed to load page: 404';
  }
}

class FakeSummarizer extends Fake implements Summarizer {
  String? content;
  String? query;

  @override
  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    this.content = content;
    this.query = query;
    return 'A short summary.';
  }
}
