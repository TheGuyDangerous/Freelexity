enum SearchProviderType {
  brave('Brave Search', 'Brave'),
  google('Google Search', 'Google');

  const SearchProviderType(this.label, this.shortLabel);

  final String label;

  final String shortLabel;

  bool get requiresApiKey => this == SearchProviderType.brave;

  static SearchProviderType? tryParse(String? name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }
}

class SearchResult {
  const SearchResult({
    required this.title,
    required this.url,
    required this.provider,
    this.description = '',
    this.date,
  });

  final String title;
  final String url;
  final String description;

  final String? date;
  final SearchProviderType provider;

  String get domain => hostWithoutWww(url);

  String get favicon => faviconFor(domain);

  Map<String, dynamic> toMap() => {
    'title': title,
    'url': url,
    'description': description,
    'date': date,
    'favicon': favicon,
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
