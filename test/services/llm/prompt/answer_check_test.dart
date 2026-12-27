import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/answer_check.dart';

void main() {
  const content =
      '[1] Swiss (a.org): Bern is the seat of the government of Switzerland';

  test('names are only compared when the sources use the same language', () {
    final french = AnswerCheck('quelle est la capitale de la Suisse', content);
    const answer = 'Berne est la capitale de la Suisse.';
    expect(french.answer(answer), answer);

    final english = AnswerCheck('what is the capital', content);
    expect(english.answer('It lies near Germany.'), isEmpty);
  });

  test('a cut-off answer keeps its mark when its last sentence goes', () {
    final check = AnswerCheck('q', '[1] a (b): Bees hum');

    expect(check.answer('Bees hum. It was 1955. …'), 'Bees hum. …');
    expect(check.answer('It was 1955. …'), isEmpty);
  });
}
