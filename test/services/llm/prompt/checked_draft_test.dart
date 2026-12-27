import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/checked_answer.dart';
import 'package:freelexity/utils/whole_words.dart';

void main() {
  test('a sentence does not blink while its number is being written', () {
    const answer = 'Australia won the world cup in 2023. It was close.';
    final shown = [
      for (var end = 1; end <= answer.length; end++)
        wholeWords(
          checkedDraft(
            answer.substring(0, end),
            question: 'who won',
            content: '[1] Cup (a): Australia won the world cup in 2023',
          ),
        ),
    ];

    expect(shown, contains('Australia won the world cup in'));
    expect(shown.last, startsWith('Australia won the world cup in 2023 [1].'));
    for (var i = 11; i < shown.length; i++) {
      expect(shown[i].length, greaterThanOrEqualTo(shown[i - 1].length));
    }
  });
}
