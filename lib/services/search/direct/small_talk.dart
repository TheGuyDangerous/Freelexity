import '../../../utils/words.dart';
import 'small_talk_phrases.dart';

const int _longestPhrase = 7;

final RegExp _repeatedLetter = RegExp(r'(\p{L})\1+', unicode: true);

final Set<String> _known = {
  for (final phrase in smallTalkPhrases) _simplified(wordsOf(phrase)),
};

bool isSmallTalk(String text) {
  final words = wordsOf(text);
  if (words.isEmpty || words.length > _longestPhrase) return false;
  return _known.contains(_simplified(words));
}

String _simplified(List<String> words) =>
    words.join(' ').replaceAllMapped(_repeatedLetter, (letters) => letters[1]!);
