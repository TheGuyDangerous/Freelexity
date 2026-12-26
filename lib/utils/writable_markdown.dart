final RegExp _startOfMark = RegExp(r'^\s*([-*+=#>_~`]+|\d+[.)]?)\s*$');
final RegExp _openLink = RegExp(r'!?\[([^\[\]]*)(\]\([^()\s]*)?$');
final RegExp _tableLine = RegExp(r'^\s*\|');
final RegExp _tableRuler = RegExp(r'^\s*\|(\s*:?-+:?\s*\|)+\s*$');
final RegExp _openMark = RegExp(r'\*\*|~~|`|(?<![\w*])\*(?=\S)|(?<=\S)\*');

String writableMarkdown(String text) {
  final lines = text.split('\n');
  final fences = lines.where((line) => line.trimLeft().startsWith('```'));
  if (fences.length.isOdd) return '$text\n```';

  if (_startOfMark.hasMatch(lines.last)) lines.removeLast();
  _dropOpenTable(lines);
  if (lines.isEmpty) return '';
  lines.last = _closeMarks(lines.last.replaceFirstMapped(_openLink, _linkText));
  return lines.join('\n');
}

String _linkText(Match link) => int.tryParse(link[1]!) == null ? link[1]! : '';

void _dropOpenTable(List<String> lines) {
  if (lines.isEmpty || !_tableLine.hasMatch(lines.last)) return;
  final start = lines.lastIndexWhere((line) => !_tableLine.hasMatch(line)) + 1;
  final hasRuler =
      lines.length > start + 1 && _tableRuler.hasMatch(lines[start + 1]);
  if (!hasRuler) {
    lines.removeRange(start, lines.length);
  } else if (_borders(lines.last) < _borders(lines[start + 1])) {
    lines.removeLast();
  }
}

int _borders(String row) => '|'.allMatches(row).length;

String _closeMarks(String line) {
  final open = <String>[];
  final body = line.replaceFirst(RegExp(r'^\s*[*+-]\s'), '');
  for (final match in _openMark.allMatches(body)) {
    final mark = match[0]!;
    if (open.contains('`') && mark != '`') continue;
    open.contains(mark) ? open.remove(mark) : open.add(mark);
  }
  var closed = line.trimRight();
  for (final mark in open.reversed) {
    closed = closed.endsWith(mark)
        ? closed.substring(0, closed.length - mark.length).trimRight()
        : '$closed$mark';
  }
  return closed;
}
