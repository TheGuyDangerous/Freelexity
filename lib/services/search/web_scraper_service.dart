import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart';

import '../../utils/timeouts.dart';

class WebScraperService {
  WebScraperService({this._client});

  final http.Client? _client;

  static bool isFailure(String text) => _failure.hasMatch(text.trimLeft());

  static final _failure = RegExp(
    r'^(Failed to load page|Error scraping content|No content found)',
  );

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

    final mainContent =
        body.querySelector('main') ??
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
