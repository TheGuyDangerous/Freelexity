import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/sentence_end.dart';

void main() {
  final sentence = RegExp('\\S.*?$sentenceEnd');
  List<String?> sentencesOf(String text) => [
    for (final match in sentence.allMatches(text)) match[0],
  ];

  test('Hindi sentences end at the danda, whatever word stands before', () {
    expect(sentencesOf('हत्या 1948 में हुई। वे दिल्ली में थे।'), [
      'हत्या 1948 में हुई।',
      'वे दिल्ली में थे।',
    ]);
  });

  test('a short form does not end a sentence', () {
    for (final text in [
      'यह 300 ई. पू. में बना।',
      'डॉ. राम आए।',
      'He met Dr. Who in the U.S. last year.',
    ]) {
      expect(sentencesOf(text), [text]);
    }
  });
}
