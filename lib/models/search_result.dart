enum SearchProviderType {
  google('Google');

  const SearchProviderType(this.label);

  final String label;
}

class SearchResult {
  const SearchResult({
    required this.title,
    required this.url,
    required this.site,
    required this.provider,
    this.description = '',
    this.isLinkHidden = false,
  });

  factory SearchResult.fromMap(Map<String, dynamic> map) => SearchResult(
    title: map['title'] as String,
    url: map['url'] as String,
    site: map['site'] as String,
    description: map['description'] as String,
    isLinkHidden: map['isLinkHidden'] as bool,
    provider: SearchProviderType.values.byName(map['provider'] as String),
  );

  final String title;
  final String url;
  final String site;
  final String description;
  final bool isLinkHidden;
  final SearchProviderType provider;

  Map<String, dynamic> toMap() => {
    'title': title,
    'url': url,
    'site': site,
    'description': description,
    'isLinkHidden': isLinkHidden,
    'provider': provider.name,
  };

  @override
  String toString() => 'SearchResult($title, $url)';
}

class ImageResult {
  const ImageResult({required this.url, this.websiteName, this.favicon});

  final String url;

  final String? websiteName;
  final String? favicon;

  Map<String, String?> toMap() => {
    'url': url,
    'websiteName': websiteName,
    'favicon': favicon,
  };

  @override
  String toString() => 'ImageResult($url, $websiteName)';
}

String hostWithoutWww(String url) {
  final host = Uri.tryParse(url)?.host ?? '';
  return host.startsWith('www.') ? host.substring(4) : host;
}

String faviconFor(String domain) =>
    'https://www.google.com/s2/favicons?domain=$domain&sz=64';

String siteOf(Map<String, dynamic> result) {
  final site = result['site'] as String? ?? '';
  return site.isEmpty ? hostWithoutWww(result['url'] as String? ?? '') : site;
}
