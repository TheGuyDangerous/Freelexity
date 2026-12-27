import '../../../utils/words.dart';

Set<String> tellingWords(String text) => {
  for (final word in wordsOf(text))
    if (word.length > 3 || int.tryParse(word) != null) word,
};
