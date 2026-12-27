import 'kept_sentences.dart';
import 'telling_words.dart';

const double _fewestNewWords = 0.3;

String withoutRepeats(String answer, {String written = ''}) {
  final said = <Set<String>>[];
  bool isNew(String sentence) {
    final words = tellingWords(sentence);
    final isPoint = sentence.startsWith('**');
    if (words.isEmpty || isPoint) return true;
    final isRepeated = said.any(
      (earlier) =>
          words.difference(earlier).length <= words.length * _fewestNewWords,
    );
    said.add(words);
    return !isRepeated;
  }

  keptSentences(written, isNew);
  return keptSentences(answer, isNew);
}
