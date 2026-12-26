import 'package:html/dom.dart';

import 'google_dom.dart';
import 'google_links.dart';

final RegExp _scriptImage = RegExp(
  r'\["(https?:(?:\\?/){2}[^"\s]+?\.(?:jpe?g|png|gif|webp)(?:\?[^"\s]*)?)",\s*\d+,\s*\d+\]',
  caseSensitive: false,
);
final RegExp _jsUnicodeEscape = RegExp(r'\\u([0-9a-fA-F]{4})');

class GoogleImage {
  final String url;
  final String? pageUrl;

  const GoogleImage(this.url, {this.pageUrl});
}

List<GoogleImage> imagesInTiles(Document document) {
  final root = resultsRoot(document);
  if (root == null) return [];

  final images = <GoogleImage>[];
  for (final image in root.querySelectorAll('img')) {
    final href = closest(image, isLink)?.attributes['href'];
    final target = _imageBehindLink(href);
    final url = target?.url ?? _imageSource(image);
    if (url == null || !_isContentImage(url) || _isTiny(image)) continue;

    final tile = closest(image, (e) => e.attributes.containsKey('data-lpage'));
    final pageUrl =
        target?.pageUrl ??
        tile?.attributes['data-lpage'] ??
        resolveGoogleLink(href);
    images.add(GoogleImage(url, pageUrl: pageUrl));
  }
  return images;
}

List<GoogleImage> imagesInScripts(Document document) {
  final images = <GoogleImage>[];
  for (final script in document.querySelectorAll('script')) {
    for (final match in _scriptImage.allMatches(script.text)) {
      final url = _unescapeJs(match.group(1)!);
      if (_isContentImage(url)) images.add(GoogleImage(url));
    }
  }
  return images;
}

GoogleImage? _imageBehindLink(String? href) {
  if (href == null || !href.contains('imgres')) return null;
  final uri = Uri.tryParse(href);
  if (uri == null || !uri.path.endsWith('/imgres')) return null;
  final url = queryParameter(uri, 'imgurl');
  if (url == null) return null;
  return GoogleImage(url, pageUrl: queryParameter(uri, 'imgrefurl'));
}

String? _imageSource(Element image) {
  for (final attribute in const ['data-iurl', 'data-src', 'src']) {
    final value = image.attributes[attribute]?.trim();
    if (value == null) continue;
    if (value.startsWith('https://') || value.startsWith('http://')) {
      return value;
    }
  }
  return null;
}

bool _isContentImage(String url) {
  final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
  if (host.isEmpty || url.contains('favicon')) return false;
  if (host.endsWith('gstatic.com')) return host.startsWith('encrypted-tbn');
  return !isGoogleHost(host);
}

bool _isTiny(Element image) {
  final width = int.tryParse(image.attributes['width'] ?? '');
  final height = int.tryParse(image.attributes['height'] ?? '');
  return (width != null && width < 40) || (height != null && height < 40);
}

String _unescapeJs(String value) => value
    .replaceAllMapped(
      _jsUnicodeEscape,
      (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)),
    )
    .replaceAll(r'\/', '/');
