import 'search_result.dart';

class AnswerSource {
  final String title;
  final String url;
  final String _site;
  final String snippet;
  final String content;
  final bool isLinkHidden;

  const AnswerSource({
    required this.title,
    required this.url,
    this._site = '',
    this.snippet = '',
    this.content = '',
    this.isLinkHidden = false,
  });

  factory AnswerSource.fromSearchResult(Map<String, dynamic> result) {
    return AnswerSource(
      title: (result['title'] ?? '').toString(),
      url: (result['url'] ?? '').toString(),
      site: (result['site'] ?? '').toString(),
      snippet: (result['description'] ?? '').toString(),
      content: (result['scrapedContent'] ?? '').toString(),
      isLinkHidden: result['isLinkHidden'] == true,
    );
  }

  String get site => _site.isEmpty ? hostWithoutWww(url) : _site;

  AnswerSource withContent(String content) => AnswerSource(
    title: title,
    url: url,
    site: site,
    snippet: snippet,
    content: content,
    isLinkHidden: isLinkHidden,
  );

  Map<String, dynamic> toSearchResult() => {
    'title': title,
    'url': url,
    'site': site,
    'description': snippet,
    'scrapedContent': content,
    'isLinkHidden': isLinkHidden,
  };
}
