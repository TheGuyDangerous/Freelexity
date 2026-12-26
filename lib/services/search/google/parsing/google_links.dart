import '../../../../utils/search_language.dart';

final RegExp _googleHost = RegExp(r'^(www\.)?google\.[a-z.]+$');
final RegExp _googleSearchPaths = RegExp(
  r'^/(search|url|maps|imgres|preferences|setprefs|advanced_search|webhp)?(/|$)',
);

bool isGoogleHost(String host) => _googleHost.hasMatch(host);

Uri googleSearchUrl(String query, Map<String, String> more) => Uri.https(
  'www.google.com',
  '/search',
  {'q': query, 'hl': SearchLanguage.code(), ...more},
);

String? resolveGoogleLink(String? href) {
  if (href == null) return null;
  href = href.trim();
  if (href.isEmpty || href.startsWith('#')) return null;

  final uri = Uri.tryParse(href);
  if (uri == null) return null;
  final absolute = uri.hasScheme
      ? uri
      : Uri.https('www.google.com', '/').resolveUri(uri);

  if (isGoogleHost(absolute.host) && absolute.path == '/url') {
    final target =
        queryParameter(absolute, 'q') ?? queryParameter(absolute, 'url');
    if (target == null) return null;
    final targetUri = Uri.tryParse(target);
    if (targetUri == null || !targetUri.hasScheme) return null;
    return _isExternal(targetUri) ? target : null;
  }

  return uri.hasScheme && _isExternal(absolute) ? href : null;
}

String? queryParameter(Uri uri, String name) {
  try {
    final value = uri.queryParameters[name];
    return value == null || value.isEmpty ? null : value;
  } on FormatException {
    return null;
  } on ArgumentError {
    return null;
  }
}

bool _isExternal(Uri uri) {
  if (uri.scheme != 'http' && uri.scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return false;
  if (isGoogleHost(host) && _googleSearchPaths.hasMatch(uri.path)) return false;
  return !(host.startsWith('maps.google.') ||
      host.startsWith('translate.google.') ||
      host == 'webcache.googleusercontent.com' ||
      host.endsWith('googleadservices.com'));
}
