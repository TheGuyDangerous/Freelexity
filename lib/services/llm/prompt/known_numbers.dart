const int _everydayNumber = 12;
const Set<String> _alwaysKnown = {'24', '100'};

final RegExp _number = RegExp(r'\d+(?:[.,:/]\d+)*');
final RegExp _sentence = RegExp(
  r'.*?(?:(?<!\b(?:Dr|Mr|Mrs|St|Rs|vs|e\.g|i\.e))[.!?।]+(?=\s|$)|$)',
);
final RegExp _pointMark = RegExp(r'^\s*(?:[-*]|\d+\.)\s');
final RegExp _heading = RegExp(r'^#{1,6}\s');
final RegExp _emptyHeadings = RegExp(r'(^|\n)## [^\n]*\n*(?=\n## |$)');

String withKnownNumbers(String answer, String known) {
  final numbers = _numbersIn(known);
  bool isKnown(String text) => _numbersIn(text).every(
    (number) =>
        numbers.contains(number) ||
        _alwaysKnown.contains(number) ||
        (int.tryParse(number) ?? _everydayNumber + 1) <= _everydayNumber,
  );

  final kept = <String>[];
  var isCode = false;
  for (final line in answer.split('\n')) {
    if (line.startsWith('```')) isCode = !isCode;
    if (isCode || _heading.hasMatch(line) || isKnown(line)) {
      kept.add(line);
    } else if (line.startsWith('|')) {
      kept.add(
        line.split('|').map((cell) => isKnown(cell) ? cell : ' – ').join('|'),
      );
    } else {
      final mark = _pointMark.stringMatch(line) ?? '';
      final text = _sentence
          .allMatches(line.substring(mark.length))
          .map((match) => match[0]!)
          .where(isKnown)
          .join()
          .trim();
      if (text.isNotEmpty) kept.add('$mark$text');
    }
  }
  return kept.join('\n').replaceAll(_emptyHeadings, r'').trim();
}

Set<String> _numbersIn(String text) => {
  for (final match in _number.allMatches(text))
    match[0]!.replaceAll(RegExp('[,:]'), ''),
};
