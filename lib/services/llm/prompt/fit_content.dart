const double _latinLetter = 0.27;
const double _otherLetter = 1.2;

int roughTokens(String text) {
  final other = text.runes.where((letter) => letter > 0x24F).length;
  final latin = text.runes.length - other;
  return (latin * _latinLetter + other * _otherLetter).ceil();
}

String fitContent(String content, int maxTokens) {
  final kept = <String>[];
  var left = maxTokens;
  for (final line in content.split('\n')) {
    final tokens = roughTokens(line);
    if (tokens > left) {
      if (kept.isNotEmpty) break;
      return line.substring(0, line.length * left ~/ tokens);
    }
    left -= tokens;
    kept.add(line);
  }
  return kept.join('\n');
}
