import 'search_result.dart';

class AnswerSource {
  final String title;
  final String url;
  final String _site;
  final String snippet;
  final String content;
  final bool isLinkHidden;
  final String? icon;
  final String? picture;
  final bool isVideo;

  const AnswerSource({
    required this.title,
    required this.url,
    this._site = '',
    this.snippet = '',
    this.content = '',
    this.isLinkHidden = false,
    this.icon,
    this.picture,
    this.isVideo = false,
  });

  factory AnswerSource.fromSearchResult(Map<String, dynamic> result) {
    return AnswerSource(
      title: (result['title'] ?? '').toString(),
      url: (result['url'] ?? '').toString(),
      site: (result['site'] ?? '').toString(),
      snippet: (result['description'] ?? '').toString(),
      content: (result['scrapedContent'] ?? '').toString(),
      isLinkHidden: result['isLinkHidden'] == true,
      icon: result['icon'] as String?,
      picture: result['picture'] as String?,
      isVideo: result['isVideo'] == true,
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
    icon: icon,
    picture: picture,
    isVideo: isVideo,
  );

  Map<String, dynamic> toSearchResult() => {
    'title': title,
    'url': url,
    'site': site,
    'description': snippet,
    'scrapedContent': content,
    'isLinkHidden': isLinkHidden,
    'icon': ?icon,
    'picture': ?picture,
    if (isVideo) 'isVideo': true,
  };
}
