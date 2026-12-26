import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/answer_form.dart';
import 'package:freelexity/services/llm/prompt/question_form.dart';

void main() {
  for (final (question, form) in [
    ('how do bees make honey', AnswerForm.explanation),
    ('best street food in Varanasi', AnswerForm.explanation),
    ('UPI kaise kaam karta hai', AnswerForm.explanation),
    ('who won the last cricket world cup', AnswerForm.fact),
    ('what is the daily UPI limit?', AnswerForm.fact),
    ('भारत का संविधान कब लागू हुआ', AnswerForm.fact),
    ('last cricket world cup kisne jeeta tha', AnswerForm.fact),
    ('difference between ghee and butter', AnswerForm.comparison),
    ('flutter bloc vs riverpod', AnswerForm.comparison),
    ('घी और मक्खन में क्या अंतर है', AnswerForm.comparison),
    ('python TypeError unhashable type list fix', AnswerForm.code),
  ]) {
    test('"$question" gets the form ${form.name}', () {
      expect(formFor(question), form);
    });
  }

  test('a long question is explained, also when it asks for how many', () {
    expect(
      formFor(
        'how many years of night shifts are bad for the heart and what can I '
        'do about it',
      ),
      AnswerForm.explanation,
    );
  });
}
