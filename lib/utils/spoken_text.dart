String toSpokenText(String markdown, {int maxChars = 450}) {
  var text = markdown.replaceAll(RegExp(r'```[\s\S]*?```'), ' ');
  text = text.replaceAllMapped(
    RegExp(r'!?\[([^\]]*)\]\([^)]*\)'),
    (m) => m.group(1) ?? '',
  );
  text = text.replaceAll(RegExp(r'\s*\[\d+(?:\s*[,-]\s*\d+)*\]'), '');
  text = text.replaceAllMapped(
    RegExp(r'(\*\*|__)(.+?)\1'),
    (m) => m.group(2) ?? '',
  );
  text = text.replaceAllMapped(
    RegExp(r'(?<![\w*])[*_](\S(?:.*?\S)?)[*_](?![\w*])'),
    (m) => m.group(1) ?? '',
  );
  text = text
      .replaceAll(RegExp(r'^[ \t]*\|[ \t|:-]+$', multiLine: true), '')
      .replaceAll(RegExp(r'^[ \t]*\||\|[ \t]*$', multiLine: true), '')
      .replaceAll(RegExp(r'[ \t]*\|[ \t]*'), ', ');
  text = text.replaceAll('`', '').replaceAll('*', '');

  final lines = <String>[];
  for (var line in text.split('\n')) {
    line = line
        .replaceFirst(RegExp(r'^\s{0,3}#{1,6}\s*'), '')
        .replaceFirst(RegExp(r'^\s*>\s?'), '')
        .replaceFirst(RegExp(r'^\s*(?:[-+•]|\d+[.)])\s+'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (line.isEmpty) continue;
    if (!RegExp(r'[.!?:;,]$').hasMatch(line)) line = '$line.';
    lines.add(line);
  }
  final plain = lines.join(' ');
  if (plain.length <= maxChars) return plain;

  final sentences = plain.split(RegExp(r'(?<=[.!?])\s+'));
  final buffer = StringBuffer();
  for (final sentence in sentences) {
    final separator = buffer.isEmpty ? '' : ' ';
    if (buffer.length + separator.length + sentence.length > maxChars) break;
    buffer
      ..write(separator)
      ..write(sentence);
  }
  if (buffer.isNotEmpty) return buffer.toString();

  final cut = plain.substring(0, maxChars);
  final lastSpace = cut.lastIndexOf(' ');
  return '${(lastSpace > 0 ? cut.substring(0, lastSpace) : cut).trim()}…';
}
