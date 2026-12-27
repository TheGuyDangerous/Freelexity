import 'kept_sentences.dart';

const int _everydayNumber = 12;
const Set<String> _alwaysKnown = {'24', '100'};

const String _spacedThousands = r'(?<!\d)\d{1,3}(?:(?:, \d{3}| 000)(?!\d))+';
final RegExp _number = RegExp('$_spacedThousands|\\d+(?:[.,:/]\\d+)*');

String withKnownNumbers(String answer, String known) {
  final numbers = _numbersIn(known);
  bool isKnown(String text) => _numbersIn(text).every(
    (number) =>
        numbers.contains(number) ||
        _alwaysKnown.contains(number) ||
        (int.tryParse(number) ?? _everydayNumber + 1) <= _everydayNumber,
  );

  return keptSentences(answer, isKnown, isCellKept: isKnown);
}

Set<String> _numbersIn(String text) => {
  for (final match in _number.allMatches(text))
    match[0]!.replaceAll(RegExp('[,: ]'), ''),
};
