import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart';

import '../utils/timeouts.dart';

class WebScraperService {
  /// [client] lets tests stub the network. Without it each request goes
  /// through the top-level `http` functions, as before.
  WebScraperService({http.Client? client}) : _client = client;

  final http.Client? _client;

  /// Whether [text] is one of the placeholders [scrapeContent] returns when
  /// it could not read a page, rather than text from the page. They stay in
  /// English because they also go to the summarizer, so screens that show
  /// scraped text put a message in the app's language in their place.
  static bool isFailure(String text) => _failure.hasMatch(text.trimLeft());

  static final _failure =
      RegExp(r'^(Failed to load page|Error scraping content|No content found)');

  Future<String> scrapeContent(String url) async {
    try {
      final get = _client?.get ?? http.get;
      final response = await get(Uri.parse(url)).timeout(pageTimeout);
      if (response.statusCode == 200) {
        final document = parse(_decodeBody(response));
        return _extractMainContent(document);
      } else {
        return 'Failed to load page: ${response.statusCode}';
      }
    } catch (e) {
      return 'Error scraping content: $e';
    }
  }

  /// package:http decodes a body as latin1 when the Content-Type has no
  /// charset, which garbles the many UTF-8 pages served as a bare
  /// "text/html". In that case try UTF-8 first and keep latin1 as the
  /// fallback for bytes that are not valid UTF-8.
  String _decodeBody(http.Response response) {
    final contentType = response.headers['content-type'] ?? '';
    if (contentType.toLowerCase().contains('charset=')) {
      return response.body;
    }
    try {
      return utf8.decode(response.bodyBytes);
    } on FormatException {
      return response.body;
    }
  }

  String _extractMainContent(Document document) {
    final body = document.body;
    if (body == null) return 'No content found';

    body
        .querySelectorAll('script, style, nav, footer, header')
        .forEach((element) => element.remove());

    final mainContent = body.querySelector('main') ??
        body.querySelector('article') ??
        body.querySelector('#content') ??
        body;

    final paragraphs = mainContent.querySelectorAll('p');
    if (paragraphs.isNotEmpty) {
      return paragraphs.map((p) => p.text).join('\n\n');
    }

    return mainContent.text.trim();
  }
}
