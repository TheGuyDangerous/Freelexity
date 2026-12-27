import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/answer_check.dart';
import 'package:freelexity/utils/whole_words.dart';

void main() {
  test('a sentence does not blink while its number is being written', () {
    const answer = 'Australia won the world cup in 2023. It was close.';
    const check = AnswerCheck(
      'who won',
      '[1] Cup (a): Australia won the world cup in 2023',
    );
    final shown = [
      for (var end = 1; end <= answer.length; end++)
        wholeWords(check.draft(answer.substring(0, end))),
    ];

    expect(shown, contains('Australia won the world cup in'));
    expect(shown.last, startsWith('Australia won the world cup in 2023 [1].'));
    for (var i = 11; i < shown.length; i++) {
      expect(shown[i].length, greaterThanOrEqualTo(shown[i - 1].length));
    }
  });

  test('a cut-off answer keeps its mark when its last sentence goes', () {
    const check = AnswerCheck('q', '[1] a (b): Bees hum');

    expect(check.answer('Bees hum. It was 1955. …'), 'Bees hum. …');
    expect(check.answer('It was 1955. …'), isEmpty);
  });
}
