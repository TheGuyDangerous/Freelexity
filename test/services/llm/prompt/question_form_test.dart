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
    ('sort a list in python', AnswerForm.code),
    ('how tall is the Eiffel Tower', AnswerForm.fact),
    ('swift code of SBI', AnswerForm.explanation),
    ('taylor swift songs', AnswerForm.explanation),
    ('how do chemicals react', AnswerForm.explanation),
    ('how to sleep better', AnswerForm.explanation),
    ('how to clean old coins', AnswerForm.explanation),
    ('how to repair or replace a faucet', AnswerForm.explanation),
    ('what happens when you do not sleep', AnswerForm.explanation),
    ('why do leaves fall when it gets cold', AnswerForm.explanation),
    ('which is better, tea or coffee', AnswerForm.comparison),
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
