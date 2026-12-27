import '../../../utils/whole_words.dart';
import 'cut_off_answer.dart';
import 'known_names.dart';
import 'known_numbers.dart';
import 'leading_numbers.dart';
import 'question_language.dart';
import 'source_numbers.dart';
import 'without_repeats.dart';

class AnswerCheck {
  final String question;
  final String content;
  final String written;
  late final bool _hasSameNames =
      answerLanguage(question) == answerLanguage(content);

  AnswerCheck(this.question, this.content, {this.written = ''});

  String answer(String text) {
    final checked = _checked(withoutCutOffMark(text));
    final isUnfinished = isCutOff(text) && checked.isNotEmpty;
    return isUnfinished ? withCutOffMark(checked) : checked;
  }

  String draft(String text) {
    final shown = withoutLeadingNumbers(text);
    final whole = wholeWords(shown);
    return _checked(whole) + shown.substring(whole.length);
  }

  String _checked(String text) {
    final known = '$content $question';
    final numbers = withKnownNumbers(withoutLeadingNumbers(text), known);
    final facts = _hasSameNames ? withKnownNames(numbers, known) : numbers;
    return withSourceNumbers(withoutRepeats(facts, written: written), content);
  }
}
