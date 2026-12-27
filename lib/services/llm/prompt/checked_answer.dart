import '../../../utils/whole_words.dart';
import 'known_numbers.dart';
import 'source_numbers.dart';

String checkedAnswer(
  String answer, {
  required String question,
  required String content,
}) =>
    withSourceNumbers(withKnownNumbers(answer, '$content $question'), content);

String checkedDraft(
  String draft, {
  required String question,
  required String content,
}) {
  final whole = wholeWords(draft);
  final checked = checkedAnswer(whole, question: question, content: content);
  return checked + draft.substring(whole.length);
}
