import '../../../utils/words.dart';
import 'answer_form.dart';

const int _longFact = 12;

final RegExp _howMuch = RegExp(
  r'\bhow (many|much|tall|old|long|far|big|high)\b',
);
final RegExp _choice = RegExp(
  r'\b(or|compare|comparer|comparar|better than|(which .*|what is |whats )better)\b',
);

const Set<String> _comparing = {
  ...{'vs', 'versus', 'difference', 'differences', 'diferencia', 'diferencias'},
  ...{'différence', 'différences', 'अंतर', 'फर्क', 'फ़र्क', 'तुलना', 'antar'},
  ...{'fark', 'farak'},
};

const Set<String> _askingForReasons = {
  ...{'how', 'why', 'explain', 'happens', 'cómo', 'comment', 'pourquoi'},
  ...{'कैसे', 'क्यों', 'kaise', 'kyun', 'kyu', 'kyon'},
};

const Set<String> _askingForAFact = {
  ...{'who', 'when', 'where', 'which', 'whose', 'many'},
  ...{'capital', 'price', 'cost', 'limit', 'date', 'age', 'population'},
  ...{'quién', 'cuándo', 'dónde', 'cuánto', 'cuánta', 'cuántos', 'cuántas'},
  ...{'qui', 'quand', 'où', 'combien', 'prix', 'precio'},
  ...{'कब', 'कौन', 'किसने', 'कहाँ', 'कहां', 'कितना', 'कितनी', 'कितने'},
  ...{'kab', 'kaun', 'kisne', 'kahan', 'kitna', 'kitni', 'kitne'},
};

const Set<String> _programming = {
  ...{'javascript', 'typescript', 'kotlin', 'swiftui', 'flutter', 'sql', 'css'},
  ...{'html', 'regex', 'bash', 'typeerror', 'syntaxerror'},
  'nullpointerexception',
};
const Set<String> _alsoOtherThings = {'python', 'java', 'dart', 'react'};
const Set<String> _aboutCode = {
  ...{'code', 'list', 'string', 'array', 'dictionary', 'dict', 'function'},
  ...{'loop', 'class', 'error', 'exception', 'install', 'sort', 'null', 'file'},
  ...{'import', 'async', 'hook', 'hooks', 'component', 'json', 'api', 'script'},
  ...{'program', 'programming', 'variable', 'convert', 'state', 'app'},
};

AnswerForm formFor(String question) {
  final text = question.toLowerCase().replaceAll(_howMuch, 'many');
  final words = wordsOf(text);
  bool has(Set<String> some) => words.any(some.contains);

  final wantsReasons = has(_askingForReasons);
  if (has(_comparing) || !wantsReasons && _choice.hasMatch(text)) {
    return AnswerForm.comparison;
  }
  if (has(_programming) || has(_alsoOtherThings) && has(_aboutCode)) {
    return AnswerForm.code;
  }
  if (!wantsReasons && words.length <= _longFact && has(_askingForAFact)) {
    return AnswerForm.fact;
  }
  return AnswerForm.explanation;
}
