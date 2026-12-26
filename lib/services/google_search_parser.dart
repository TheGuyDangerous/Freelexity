import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

import 'search_provider.dart';

const _nonOrganicSelector =
    '#tads, #tadsb, #bottomads, [data-text-ad], '
    '.related-question-pair, [jsname="yEVEwb"]';

const _resultContainerClasses = {'tF2Cxc', 'g', 'N54PNb', 'Gx5Zad', 'MjjYud'};

const _snippetSelectors = [
  'div.VwiC3b',
  '[data-sncf="1"]',
  'div.IsZvec',
  'span.aCOpRe',
  'div.BNeawe.s3v9rd',
];

const _dateSelector = 'span.LEwnzc, span.MUxGbd.wuQ4Ob.WZ8Tjf, span.r0bn4c';

final _whitespace = RegExp(r'\s+');
final _leadingSeparators = RegExp(r'^[\s·—–-]+');
final _trailingSeparators = RegExp(r'[\s·—–-]+$');
final _googleHost = RegExp(r'^(www\.)?google\.[a-z.]+$');
final _googleSearchPaths = RegExp(
  r'^/(search|url|maps|imgres|preferences|setprefs|advanced_search|webhp)?(/|$)',
);

final _scriptImagePattern = RegExp(
  r'\["(https?:(?:\\?/){2}[^"\s]+?\.(?:jpe?g|png|gif|webp)(?:\?[^"\s]*)?)",\s*\d+,\s*\d+\]',
  caseSensitive: false,
);
final _jsUnicodeEscape = RegExp(r'\\u([0-9a-fA-F]{4})');

class GoogleWebPage {
  const GoogleWebPage({
    required this.results,
    required this.hasNextPage,
    this.blockReason,
  });

  final List<SearchResult> results;
  final bool hasNextPage;

  final SearchBlockReason? blockReason;
}

class GoogleImagePage {
  const GoogleImagePage({required this.results, this.blockReason});

  final List<ImageResult> results;
  final SearchBlockReason? blockReason;
}

GoogleWebPage parseGoogleWebPage(String html, {int maxResults = 10}) {
  final document = html_parser.parse(html);
  final blockReason = _blockReason(document, html);
  if (blockReason != null) {
    return GoogleWebPage(
      results: const [],
      hasNextPage: false,
      blockReason: blockReason,
    );
  }
  return GoogleWebPage(
    hasNextPage: _hasNextPage(document),
    results: _webResults(document, maxResults),
  );
}

GoogleImagePage parseGoogleImagePage(String html, {int maxResults = 10}) {
  final document = html_parser.parse(html);
  final blockReason = _blockReason(document, html);
  if (blockReason != null) {
    return GoogleImagePage(results: const [], blockReason: blockReason);
  }
  return GoogleImagePage(results: _imageResults(document, maxResults));
}

List<SearchResult> parseGoogleWebResults(String html, {int maxResults = 10}) =>
    _webResults(html_parser.parse(html), maxResults);

List<ImageResult> parseGoogleImageResults(String html, {int maxResults = 10}) =>
    _imageResults(html_parser.parse(html), maxResults);

bool hasNextGooglePage(String html) => _hasNextPage(html_parser.parse(html));

SearchBlockReason? detectGoogleBlockPage(String html) =>
    _blockReason(html_parser.parse(html), html);

List<SearchResult> _webResults(Document document, int maxResults) {
  final root = _resultsRoot(document);
  if (root == null) return [];

  for (final block in root.querySelectorAll(_nonOrganicSelector)) {
    block.remove();
  }

  final results = <SearchResult>[];
  final seen = <String>{};
  for (final heading in root.querySelectorAll('a h3')) {
    if (results.length >= maxResults) break;

    final anchor = _closest(heading, _isLink);
    final url = resolveGoogleLink(anchor?.attributes['href']);
    if (anchor == null || url == null || !seen.add(_dedupeKey(url))) continue;

    final title = _cleanText(heading.text);
    if (title.isEmpty) continue;

    final container =
        _closest(
          anchor,
          (e) => e.classes.any(_resultContainerClasses.contains),
        ) ??
        anchor.parent ??
        anchor;
    final snippet = _snippetOf(container, anchor);
    results.add(
      SearchResult(
        title: title,
        url: url,
        description: snippet.description,
        date: snippet.date,
        provider: SearchProviderType.google,
      ),
    );
  }
  return results;
}

List<ImageResult> _imageResults(Document document, int maxResults) {
  final results = <ImageResult>[];
  final seen = <String>{};

  bool add(String imageUrl, String? pageUrl) {
    if (seen.add(imageUrl)) {
      var site = hostWithoutWww(pageUrl ?? '');
      if (site.isEmpty) site = hostWithoutWww(imageUrl);
      results.add(
        ImageResult(
          url: imageUrl,
          websiteName: site.isEmpty ? null : site,
          favicon: faviconFor(site),
        ),
      );
    }
    return results.length < maxResults;
  }

  final root = _resultsRoot(document);
  if (root != null) {
    for (final image in root.querySelectorAll('img')) {
      final link = _closest(image, _isLink);
      final imgres = _imgresTarget(link?.attributes['href']);
      final imageUrl = imgres?.image ?? _imageSource(image);
      if (imageUrl == null || !_isContentImage(imageUrl, image)) continue;

      final pageUrl =
          imgres?.page ??
          _closest(
            image,
            (e) => e.attributes.containsKey('data-lpage'),
          )?.attributes['data-lpage'] ??
          resolveGoogleLink(link?.attributes['href']);
      if (!add(imageUrl, pageUrl)) return results;
    }
  }

  if (results.isEmpty) {
    for (final script in document.querySelectorAll('script')) {
      for (final match in _scriptImagePattern.allMatches(script.text)) {
        final imageUrl = _unescapeJs(match.group(1)!);
        if (!_isContentImage(imageUrl, null)) continue;
        if (!add(imageUrl, null)) return results;
      }
    }
  }
  return results;
}

bool _hasNextPage(Document document) =>
    document.querySelector('a#pnnext, a[aria-label="Next page"]') != null;

SearchBlockReason? _blockReason(Document document, String html) {
  final hasResults =
      document.querySelector('#rso, #islrg') != null ||
      document.querySelector('#search a h3, #main a h3') != null;
  if (hasResults) return null;

  final text = _cleanText(document.body?.text ?? '').toLowerCase();
  final title = _cleanText(document.querySelector('title')?.text ?? '')
      .toLowerCase();

  if (document.querySelector(
        'form#captcha-form, .g-recaptcha, #recaptcha, script[src*="recaptcha"]',
      ) !=
      null) {
    return SearchBlockReason.captcha;
  }
  if (text.contains('unusual traffic from your computer network') ||
      text.contains('sending automated queries') ||
      document.querySelector('a[href*="/websearch/answer/86640"]') != null) {
    return SearchBlockReason.unusualTraffic;
  }
  if (document.querySelector('form[action*="consent.google."]') != null ||
      title.startsWith('before you continue')) {
    return SearchBlockReason.consent;
  }
  if (html.contains('/httpservice/retry/enablejs') ||
      text.contains('your browser is not supported anymore') ||
      text.contains('your client does not have permission') ||
      document.querySelector('a[href*="/websearch/answer/16515119"]') != null) {
    return SearchBlockReason.unsupportedClient;
  }
  return null;
}

String? resolveGoogleLink(String? href) {
  if (href == null) return null;
  href = href.trim();
  if (href.isEmpty || href.startsWith('#')) return null;

  final uri = Uri.tryParse(href);
  if (uri == null) return null;
  final absolute = uri.hasScheme
      ? uri
      : Uri.https('www.google.com', '/').resolveUri(uri);

  if (_googleHost.hasMatch(absolute.host) && absolute.path == '/url') {
    final target =
        _queryParameter(absolute, 'q') ?? _queryParameter(absolute, 'url');
    if (target == null) return null;
    final targetUri = Uri.tryParse(target);
    if (targetUri == null || !targetUri.hasScheme) return null;
    return _isExternal(targetUri) ? target : null;
  }

  return uri.hasScheme && _isExternal(absolute) ? href : null;
}

bool _isExternal(Uri uri) {
  if (uri.scheme != 'http' && uri.scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return false;
  if (_googleHost.hasMatch(host) && _googleSearchPaths.hasMatch(uri.path)) {
    return false;
  }
  return !(host.startsWith('maps.google.') ||
      host.startsWith('translate.google.') ||
      host == 'webcache.googleusercontent.com' ||
      host.endsWith('googleadservices.com'));
}

String? _queryParameter(Uri uri, String name) {
  try {
    final value = uri.queryParameters[name];
    return value == null || value.isEmpty ? null : value;
  } on FormatException {
    return null;
  } on ArgumentError {
    return null;
  }
}

Element? _resultsRoot(Document document) =>
    document.querySelector('#rso') ??
    document.querySelector('#islrg') ??
    document.querySelector('#search') ??
    document.querySelector('#main') ??
    document.body;

bool _isLink(Element element) {
  if (element.localName != 'a') return false;
  final href = element.attributes['href'];
  return href != null && href.isNotEmpty && href != '#';
}

Element? _closest(Element element, bool Function(Element) test) {
  Element? current = element.parent;
  while (current != null) {
    if (test(current)) return current;
    current = current.parent;
  }
  return null;
}

bool _isInside(Element element, Element ancestor) {
  Element? current = element;
  while (current != null) {
    if (identical(current, ancestor)) return true;
    current = current.parent;
  }
  return false;
}

({String description, String? date}) _snippetOf(
  Element container,
  Element anchor,
) {
  for (final selector in _snippetSelectors) {
    for (final element in container.querySelectorAll(selector)) {
      if (_isInside(element, anchor)) continue;
      var text = _cleanText(element.text);
      if (text.isEmpty) continue;

      String? date;
      final dateElement = element.querySelector(_dateSelector);
      if (dateElement != null) {
        final rawDate = _cleanText(dateElement.text);
        if (rawDate.isNotEmpty && text.startsWith(rawDate)) {
          text = text
              .substring(rawDate.length)
              .replaceFirst(_leadingSeparators, '');
        }
        final cleanDate = rawDate.replaceFirst(_trailingSeparators, '');
        date = cleanDate.isEmpty ? null : cleanDate;
      }
      return (description: text, date: date);
    }
  }
  return (description: '', date: null);
}

String _cleanText(String text) => text.replaceAll(_whitespace, ' ').trim();

String _dedupeKey(String url) {
  var key = url.split('#').first;
  while (key.endsWith('/')) {
    key = key.substring(0, key.length - 1);
  }
  return key.toLowerCase();
}

String? _imageSource(Element image) {
  for (final attribute in const ['data-iurl', 'data-src', 'src']) {
    final value = image.attributes[attribute]?.trim();
    if (value != null &&
        (value.startsWith('https://') || value.startsWith('http://'))) {
      return value;
    }
  }
  return null;
}

({String image, String? page})? _imgresTarget(String? href) {
  if (href == null || !href.contains('imgres')) return null;
  final uri = Uri.tryParse(href);
  if (uri == null || !uri.path.endsWith('/imgres')) return null;
  final image = _queryParameter(uri, 'imgurl');
  if (image == null) return null;
  return (image: image, page: _queryParameter(uri, 'imgrefurl'));
}

bool _isContentImage(String url, Element? image) {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return false;
  final host = uri.host.toLowerCase();
  if (url.contains('favicon')) return false;
  if (host.endsWith('gstatic.com') && !host.startsWith('encrypted-tbn')) {
    return false;
  }
  if (_googleHost.hasMatch(host)) return false;

  if (image != null) {
    final width = int.tryParse(image.attributes['width'] ?? '');
    final height = int.tryParse(image.attributes['height'] ?? '');
    if ((width != null && width < 40) || (height != null && height < 40)) {
      return false;
    }
  }
  return true;
}

String _unescapeJs(String value) => value
    .replaceAllMapped(
      _jsUnicodeEscape,
      (m) => String.fromCharCode(int.parse(m.group(1)!, radix: 16)),
    )
    .replaceAll(r'\/', '/');
