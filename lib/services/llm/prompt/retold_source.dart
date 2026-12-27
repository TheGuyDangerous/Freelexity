import 'fit_content.dart';
import 'sentence_end.dart';

const int _shortestText = 40;
const int _mostSentences = 2;

final RegExp _sentence = RegExp('\\S.*?$sentenceEnd');

class RetoldSource {
  final String number;
  final String text;
  final int sentences;

  const RetoldSource(this.number, this.text, this.sentences);

  factory RetoldSource.fitted(String number, String text, int maxTokens) {
    final fitting = fitContent(text, maxTokens);
    final whole = _sentence.allMatches(fitting).toList();
    if (whole.isEmpty || whole.last.end < _shortestText) {
      return RetoldSource(number, fitting, 1);
    }
    return RetoldSource(
      number,
      fitting.substring(0, whole.last.end),
      whole.length.clamp(1, _mostSentences),
    );
  }
}
