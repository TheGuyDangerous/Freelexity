import 'package:html/parser.dart' as html_parser;

import 'google_block_page.dart';
import 'google_image_results.dart';
import '../google_pages.dart';
import 'google_web_results.dart';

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
