import '../../../utils/words.dart';
import 'answer_form.dart';

const int _longFact = 12;

const Set<String> _comparing = {
  ...{'vs', 'versus', 'difference', 'differences', 'compare', 'better', 'or'},
  ...{'diferencia', 'diferencias', 'comparar', 'différence', 'différences'},
  ...{'comparer', 'अंतर', 'फर्क', 'फ़र्क', 'तुलना', 'antar', 'fark', 'farak'},
};

const Set<String> _askingForAFact = {
  ...{'who', 'when', 'where', 'which', 'whose', 'many', 'much', 'tall', 'old'},
  ...{'capital', 'price', 'cost', 'limit', 'date', 'age', 'population'},
  ...{'quién', 'cuándo', 'dónde', 'cuánto', 'cuánta', 'cuántos', 'cuántas'},
  ...{'qui', 'quand', 'où', 'combien', 'prix', 'precio'},
  ...{'कब', 'कौन', 'किसने', 'कहाँ', 'कहां', 'कितना', 'कितनी', 'कितने'},
  ...{'kab', 'kaun', 'kisne', 'kahan', 'kitna', 'kitni', 'kitne'},
};

const Set<String> _programming = {
  ...{'python', 'java', 'javascript', 'typescript', 'kotlin', 'swift', 'dart'},
  ...{'flutter', 'react', 'sql', 'css', 'html', 'regex', 'bash', 'code'},
  ...{'typeerror', 'syntaxerror', 'nullpointerexception', 'exception'},
};

AnswerForm formFor(String question) {
  final words = wordsOf(question);
  if (words.any(_comparing.contains)) return AnswerForm.comparison;
  if (words.any(_programming.contains)) return AnswerForm.code;
  if (words.length <= _longFact && words.any(_askingForAFact.contains)) {
    return AnswerForm.fact;
  }
  return AnswerForm.explanation;
}
