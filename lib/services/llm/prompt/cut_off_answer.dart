const String _mark = ' …';

final RegExp _sentenceEnd = RegExp(
  r'(?<!^\s*\d{1,2})[.!?।](?:[*_"”)]*(?:\s?\[[\d, ]+\])*)(?=\s|$)',
);
final RegExp _heading = RegExp(r'^(#{1,6} .*|\*\*[^*]*\*\*:?)$');

bool isCutOff(String answer) => answer.endsWith(_mark);

String withoutCutOffMark(String answer) => isCutOff(answer)
    ? answer.substring(0, answer.length - _mark.length)
    : answer;

String withCutOffMark(String answer) => '$answer$_mark';

String endAtLastSentence(String answer) {
  final lines = answer.trimRight().split('\n');
  final last = lines.removeLast();
  final ends = _sentenceEnd.allMatches(last);
  if (ends.isNotEmpty) {
    lines.add(last.substring(0, ends.last.end));
  } else if (lines.isEmpty) {
    return withCutOffMark(last);
  }
  while (lines.isNotEmpty && _isLoose(lines.last)) {
    lines.removeLast();
  }
  final text = lines.join('\n');
  final isCodeOpen = '```'.allMatches(text).length.isOdd;
  return withCutOffMark('$text${isCodeOpen ? '\n```\n' : ''}');
}

bool _isLoose(String line) =>
    line.trim().isEmpty || _heading.hasMatch(line.trim());

final RegExp _listLine = RegExp(r'^\s*([-*•|]|\d{1,2}[.)])\s');

String joinAnswer(String written, String rest) {
  if (written.isEmpty) return rest;
  if (rest.isEmpty) return written;
  if (rest.startsWith('#')) return '$written\n\n$rest';
  if (_listLine.hasMatch(rest)) return '$written\n$rest';
  return '$written $rest';
}
