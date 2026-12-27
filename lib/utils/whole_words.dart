String wholeWords(String text) {
  final end = text.lastIndexOf(RegExp(r'\s'));
  return end > 0 ? text.substring(0, end) : text;
}
