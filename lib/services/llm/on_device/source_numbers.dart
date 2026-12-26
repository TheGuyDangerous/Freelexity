import '../../../utils/words.dart';

const int _fewestSharedWords = 2;

final RegExp _source = RegExp(r'^\[(\d+)\] (.*)$', multiLine: true);
final RegExp _sentence = RegExp(
  r'[^\s][^\n]*?(?:[.!?।]+(?=\s|$)|$)',
  multiLine: true,
);
final RegExp _end = RegExp(r'[.!?।]*$');

String withSourceNumbers(String answer, String content) {
  final sources = {
    for (final source in _source.allMatches(content))
      source[1]!: _telling(source[2]!),
  };
  return answer.replaceAllMapped(_sentence, (match) {
    final sentence = match[0]!;
    final number = _closest(_telling(sentence), sources);
    if (number == null) return sentence;
    return sentence.replaceFirstMapped(_end, (end) => ' [$number]${end[0]}');
  });
}

String? _closest(Set<String> words, Map<String, Set<String>> sources) {
  String? closest;
  var most = 0;
  sources.forEach((number, sourceWords) {
    final shared = words.intersection(sourceWords).length;
    if (shared <= most) return;
    most = shared;
    closest = number;
  });
  final isSure = most >= _fewestSharedWords && most * 2 >= words.length;
  return isSure ? closest : null;
}

Set<String> _telling(String text) => {
  for (final word in wordsOf(text))
    if (word.length > 3 || int.tryParse(word) != null) word,
};
