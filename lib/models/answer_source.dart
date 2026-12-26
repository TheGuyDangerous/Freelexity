class AnswerSource {
  final String title;
  final String url;
  final String snippet;
  final String content;

  const AnswerSource({
    required this.title,
    required this.url,
    this.snippet = '',
    this.content = '',
  });

  factory AnswerSource.fromSearchResult(Map<String, dynamic> result) {
    return AnswerSource(
      title: (result['title'] ?? '').toString(),
      url: (result['url'] ?? '').toString(),
      snippet: (result['description'] ?? '').toString(),
      content: (result['scrapedContent'] ?? '').toString(),
    );
  }

  String get host {
    final host = Uri.tryParse(url)?.host ?? '';
    return host.startsWith('www.') ? host.substring(4) : host;
  }

  Map<String, dynamic> toSearchResult() => {
    'title': title,
    'url': url,
    'description': snippet,
    'scrapedContent': content,
  };
}
