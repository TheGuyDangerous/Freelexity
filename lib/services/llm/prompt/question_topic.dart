import '../../../utils/words.dart';
import 'first_letters.dart';
import 'question_language.dart';

const int _shortestWord = 3;

class QuestionTopic {
  final Set<String> _words;

  QuestionTopic(String question)
    : _words = {
        for (final word in wordsOf(question))
          if (word.length >= _shortestWord && !isCommonWord(word))
            firstLetters(word),
      };

  bool isIn(String text) {
    final shared = wordsOf(text).map(firstLetters).toSet().intersection(_words);
    return shared.length * 3 >= _words.length;
  }
}
