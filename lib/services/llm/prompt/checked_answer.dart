import 'known_numbers.dart';
import 'source_numbers.dart';

String checkedAnswer(
  String answer, {
  required String question,
  required String content,
}) =>
    withSourceNumbers(withKnownNumbers(answer, '$content $question'), content);
