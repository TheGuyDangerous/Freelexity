import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/web_scraper_service.dart';

class FakeScraper extends Fake implements WebScraperService {
  final String Function(String url) otherPage;
  final Map<String, String> pages = {};
  final List<String> scraped = [];
  final Set<String> stalled = {};

  FakeScraper({this.otherPage = _notFound});

  static String _notFound(String url) => 'Failed to load page: 404';

  @override
  Future<String> scrapeContent(String url) async {
    scraped.add(url);
    if (stalled.contains(url)) return Completer<String>().future;
    return pages[url] ?? otherPage(url);
  }
}
