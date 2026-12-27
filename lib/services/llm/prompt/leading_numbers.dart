import 'sentence_end.dart';

final RegExp _leadingNumber = RegExp(
  '(?:^|(?<=\\n)|(?<=$sentenceEnd ))\\[\\d*(?:\\] |\\]?\$)',
);

String withoutLeadingNumbers(String answer) =>
    answer.replaceAll(_leadingNumber, '');
