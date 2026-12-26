import 'package:html/dom.dart';

final RegExp _whitespace = RegExp(r'\s+');

String cleanText(String text) => text.replaceAll(_whitespace, ' ').trim();

Element? resultsRoot(Document document) =>
    document.querySelector('#rso') ??
    document.querySelector('#islrg') ??
    document.querySelector('#search') ??
    document.querySelector('#main') ??
    document.body;

Element? closest(Element element, bool Function(Element) test) {
  Element? current = element.parent;
  while (current != null) {
    if (test(current)) return current;
    current = current.parent;
  }
  return null;
}

bool isInside(Element element, Element ancestor) =>
    identical(element, ancestor) ||
    closest(element, (parent) => identical(parent, ancestor)) != null;

bool isLink(Element element) {
  if (element.localName != 'a') return false;
  final href = element.attributes['href'];
  return href != null && href.isNotEmpty && href != '#';
}
