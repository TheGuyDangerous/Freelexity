import 'sentence_end.dart';

final RegExp _sentence = RegExp('.+?(?:$sentenceEnd|\$)');
final RegExp _pointMark = RegExp(r'^\s*(?:[-*]|\d+\.)\s');
final RegExp _stepNumber = RegExp(r'^\d+(?=\.\s)');
final RegExp _heading = RegExp(r'^#{1,6}\s');
final RegExp _emptyHeadings = RegExp(r'(^|\n)## [^\n]*\n*(?=\n## |$)');

String keptSentences(
  String answer,
  bool Function(String sentence) isKept, {
  bool Function(String cell)? isCellKept,
}) {
  final kept = <String>[];
  var isCode = false;
  var step = 0;
  for (final line in answer.split('\n')) {
    if (line.startsWith('```')) isCode = !isCode;
    if (isCode || _heading.hasMatch(line)) {
      kept.add(line);
    } else if (line.isEmpty) {
      if (kept.isNotEmpty && kept.last.isNotEmpty) kept.add(line);
    } else if (line.startsWith('|')) {
      kept.add(_keptCells(line, isCellKept));
    } else {
      final mark = _pointMark.stringMatch(line) ?? '';
      final text = _sentence
          .allMatches(line.substring(mark.length))
          .map((match) => match[0]!)
          .where(isKept)
          .join()
          .trim();
      if (text.isEmpty) continue;
      kept.add('$mark$text');
    }
    final isStep = !isCode && _stepNumber.hasMatch(line);
    step = isStep ? step + 1 : 0;
    if (isStep) kept.last = kept.last.replaceFirst(_stepNumber, '$step');
  }
  return kept.join('\n').replaceAll(_emptyHeadings, '').trim();
}

String _keptCells(String line, bool Function(String cell)? isCellKept) => line
    .split('|')
    .map((cell) => isCellKept?.call(cell) ?? true ? cell : ' – ')
    .join('|');
