import 'package:html/parser.dart' as html_parser;

import '../../../models/search_result.dart';

List<SearchResult> readBraveResults(Map<String, dynamic> data, int maxResults) {
  final web = data['web'];
  final results = web is Map ? web['results'] : null;
  if (results is! List) return [];

  return results
      .whereType<Map<dynamic, dynamic>>()
      .where((r) => r['url'] is String && (r['url'] as String).isNotEmpty)
      .take(maxResults)
      .map(
        (r) => SearchResult(
          title: _plainText(r['title']),
          url: r['url'] as String,
          description: _plainText(r['description']),
          date: _textOrNull(r['age']),
          provider: SearchProviderType.brave,
        ),
      )
      .toList();
}

List<ImageResult> readBraveImages(Map<String, dynamic> data, int maxResults) {
  final results = data['results'];
  if (results is! List) return [];

  final images = <ImageResult>[];
  for (final result in results.whereType<Map<dynamic, dynamic>>()) {
    final thumbnail = result['thumbnail'];
    final url = thumbnail is Map ? thumbnail['src'] : null;
    if (url is! String || url.isEmpty) continue;

    images.add(
      ImageResult(
        url: url,
        websiteName: _textOrNull(result['source']),
        favicon: _faviconOf(result),
      ),
    );
    if (images.length >= maxResults) break;
  }
  return images;
}

String? _faviconOf(Map<dynamic, dynamic> image) {
  final metaUrl = image['meta_url'];
  return _textOrNull(
    image['favicon'] ?? (metaUrl is Map ? metaUrl['favicon'] : null),
  );
}

String? _textOrNull(Object? value) => value is String ? value : null;

String _plainText(Object? value) {
  if (value is! String || value.isEmpty) return '';
  final text = html_parser.parseFragment(value).text ?? '';
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}
