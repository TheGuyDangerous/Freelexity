import '../../../utils/words.dart';
import 'first_letters.dart';
import 'kept_sentences.dart';

final RegExp _name = RegExp(
  r'(?<=(?:^|\s)[\p{Ll}\d]\S*(?<!:) |\()\p{Lu}[\p{L}.]*(?: \p{Lu}[\p{L}.]*)*',
  unicode: true,
);

String withKnownNames(String answer, String known) {
  final sources = known.toLowerCase();
  bool isKnown(RegExpMatch name) {
    final words = wordsOf(name[0]!).where((word) => word.length > 3);
    return words.isEmpty || sources.contains(firstLetters(words.first));
  }

  return keptSentences(
    answer,
    (sentence) => _name.allMatches(sentence).every(isKnown),
  );
}
