/// The web search backends Freelexity can use.
enum SearchProviderType {
  brave('Brave Search', 'Brave'),
  google('Google Search', 'Google');

  const SearchProviderType(this.label, this.shortLabel);

  /// Full product name, the same in every language, used in messages
  /// ("Brave Search returned an error").
  final String label;

  /// Compact name, used where space is tight (the provider picker).
  final String shortLabel;

  /// Brave needs a subscription token; Google results are scraped.
  bool get requiresApiKey => this == SearchProviderType.brave;

  /// Parses a stored [name], returning null for unknown or missing values.
  static SearchProviderType? tryParse(String? name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }
}

/// A web search result in the same shape whichever provider found it.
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

  /// Publication date or age as the provider shows it ("Mar 4, 2024").
  final String? date;
  final SearchProviderType provider;

  /// The host of [url] without a leading "www.".
  String get domain => hostWithoutWww(url);

  String get favicon => faviconFor(domain);

  /// The map the rest of the app (thread screen, saved threads, summaries)
  /// works with. Both providers produce exactly these keys.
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

/// An image result in the map shape the image section already renders.
class ImageResult {
  const ImageResult({
    required this.url,
    this.websiteName,
    this.favicon,
  });

  /// Image (or thumbnail) URL.
  final String url;

  /// Where the image was found, usually a host name. Null when unknown; the
  /// image viewer names it in the app's language.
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

/// Returns the host of [url] without "www.", or an empty string when [url]
/// cannot be parsed.
String hostWithoutWww(String url) {
  final host = Uri.tryParse(url)?.host ?? '';
  return host.startsWith('www.') ? host.substring(4) : host;
}

/// A 64px favicon for [domain] from Google's favicon service, the same
/// source the sources section uses.
String faviconFor(String domain) =>
    'https://www.google.com/s2/favicons?domain=$domain&sz=64';
