import 'package:html/parser.dart' as html_parser;

import 'google_block_page.dart';
import 'google_image_results.dart';
import 'google_pages.dart';
import 'google_web_results.dart';
import '../models/search_result.dart';
import 'search_exceptions.dart';

GoogleWebPage parseGoogleWebPage(String html, {int maxResults = 10}) {
  final document = html_parser.parse(html);
  final blockReason = googleBlockReason(document, html);
  if (blockReason != null) {
    return GoogleWebPage(
      results: const [],
      hasNextPage: false,
      blockReason: blockReason,
    );
  }
  return GoogleWebPage(
    hasNextPage: hasNextPage(document),
    results: readGoogleWebResults(document, maxResults),
  );
}

GoogleImagePage parseGoogleImagePage(String html, {int maxResults = 10}) {
  final document = html_parser.parse(html);
  final blockReason = googleBlockReason(document, html);
  if (blockReason != null) {
    return GoogleImagePage(results: const [], blockReason: blockReason);
  }
  return GoogleImagePage(results: readGoogleImageResults(document, maxResults));
}

List<SearchResult> parseGoogleWebResults(String html, {int maxResults = 10}) =>
    readGoogleWebResults(html_parser.parse(html), maxResults);

List<ImageResult> parseGoogleImageResults(String html, {int maxResults = 10}) =>
    readGoogleImageResults(html_parser.parse(html), maxResults);

bool hasNextGooglePage(String html) => hasNextPage(html_parser.parse(html));

SearchBlockReason? detectGoogleBlockPage(String html) =>
    googleBlockReason(html_parser.parse(html), html);
