import 'package:html/dom.dart';

import 'google_dom.dart';

const List<String> _snippetSelectors = [
  'div.VwiC3b',
  '[data-sncf="1"]',
  'div.IsZvec',
  'span.aCOpRe',
  'div.BNeawe.s3v9rd',
];

const String _dateSelector =
    'span.LEwnzc, span.MUxGbd.wuQ4Ob.WZ8Tjf, span.r0bn4c';

final RegExp _leadingSeparators = RegExp(r'^[\s·—–-]+');
final RegExp _trailingSeparators = RegExp(r'[\s·—–-]+$');

class GoogleSnippet {
  final String description;
  final String? date;

  const GoogleSnippet({this.description = '', this.date});
}

GoogleSnippet readGoogleSnippet(Element container, Element anchor) {
  for (final selector in _snippetSelectors) {
    for (final element in container.querySelectorAll(selector)) {
      if (isInside(element, anchor)) continue;
      final text = cleanText(element.text);
      if (text.isNotEmpty) return _splitDate(element, text);
    }
  }
  return const GoogleSnippet();
}

GoogleSnippet _splitDate(Element element, String text) {
  final dateElement = element.querySelector(_dateSelector);
  if (dateElement == null) return GoogleSnippet(description: text);

  final date = cleanText(dateElement.text);
  if (date.isNotEmpty && text.startsWith(date)) {
    text = text.substring(date.length).replaceFirst(_leadingSeparators, '');
  }
  final cleanDate = date.replaceFirst(_trailingSeparators, '');
  return GoogleSnippet(
    description: text,
    date: cleanDate.isEmpty ? null : cleanDate,
  );
}
