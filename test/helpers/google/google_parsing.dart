import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/google/parsing/google_block_page.dart';
import 'package:freelexity/services/search/google/parsing/google_image_results.dart';
import 'package:freelexity/services/search/google/parsing/google_web_results.dart';
import 'package:freelexity/services/search/search_exceptions.dart';
import 'package:html/parser.dart' as html_parser;

List<SearchResult> parseGoogleWebResults(String html, {int maxResults = 10}) =>
    readGoogleWebResults(html_parser.parse(html), maxResults);

List<ImageResult> parseGoogleImageResults(String html, {int maxResults = 10}) =>
    readGoogleImageResults(html_parser.parse(html), maxResults);

bool hasNextGooglePage(String html) => hasNextPage(html_parser.parse(html));

SearchBlockReason? detectGoogleBlockPage(String html) =>
    googleBlockReason(html_parser.parse(html), html);
