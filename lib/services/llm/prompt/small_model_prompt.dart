import 'answer_form.dart';
import 'answer_grammar.dart';
import 'fit_content.dart';
import 'question_form.dart';
import 'question_language.dart';

const int _contentTokens = 1500;
const int _contentTokensToContinue = 900;
const int _lettersToContinue = 1200;

const String smallModelInstructions =
    'You explain things clearly and correctly to curious people, using the '
    'facts from numbered search results. You answer the question directly '
    'first. Then you explain it with concrete details, each fact once. You '
    'leave out what you are not sure about, you never invent facts and you '
    'never write about the results themselves.';

const List<String> closingHeadings = [
  '\n## Conclusion',
  '\n## Summary',
  '\n## In Summary',
  '\n## Additional Info',
];

final RegExp _title = RegExp(r'^(\[\d+\]) .*? \(([^()]*)\): ', multiLine: true);

const String _factInstructions =
    'You answer questions only from numbered search results. If the results '
    'do not contain the answer, you say so and stop. You never guess and '
    'never invent numbers, names or dates.';

({String system, String user, String grammar}) smallModelPrompt({
  required String question,
  required String content,
  String written = '',
  bool isShort = false,
}) {
  final asked = languageOf(question);
  final language = asked == hinglish ? 'English' : asked;
  final isHindi = language == 'Hindi';
  final isNew = written.isEmpty;
  final form = !isNew
      ? AnswerForm.continuation
      : isShort || isHindi
      ? AnswerForm.fact
      : formFor(question);
  final sources = fitContent(
    content.replaceAllMapped(_title, (line) => '${line[1]} ${line[2]}: '),
    isNew ? _contentTokens : _contentTokensToContinue,
  );
  final start = written.length > _lettersToContinue
      ? written.length - _lettersToContinue
      : 0;
  return (
    system: form == AnswerForm.fact
        ? _factInstructions
        : smallModelInstructions,
    user: [
      sources,
      'Question: $question',
      if (!isNew) 'The answer so far:\n${written.substring(start)}',
      '${form.task} Write in $language.',
    ].join('\n\n'),
    grammar: answerGrammar(form, isHindi: isHindi),
  );
}
