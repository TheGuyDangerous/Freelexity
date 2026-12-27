import 'answer_form.dart';
import 'answer_grammar.dart';
import 'fit_content.dart';
import 'question_form.dart';
import 'question_language.dart';
import 'retelling_prompt.dart';
import 'retold_sources.dart';
import 'small_model_instructions.dart';
import 'source_line.dart';

export 'small_model_instructions.dart';

const int _contentTokens = 1500;
const int _contentTokensToContinue = 900;
const int _lettersToContinue = 1200;
const int _fewestToRetell = 3;

const List<String> closingHeadings = [
  '\n## Conclusion',
  '\n## Summary',
  '\n## In Summary',
  '\n## Additional Info',
];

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
  if (form == AnswerForm.fact && !isShort) {
    final sources = retoldSources(question, content);
    if (sources.length >= _fewestToRetell) {
      return retellingPrompt(question, sources, language: language);
    }
  }
  final sources = fitContent(
    content.replaceAllMapped(
      sourceLine,
      (line) => '[${line[1]}] ${line[3]}: ${line[4]}',
    ),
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
    grammar: answerGrammar(form.grammar, isHindi: isHindi),
  );
}
