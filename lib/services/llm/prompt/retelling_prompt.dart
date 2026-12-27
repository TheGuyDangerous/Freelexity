import 'answer_grammar.dart';
import 'retelling_grammar.dart';
import 'retold_source.dart';
import 'small_model_instructions.dart';

const String _task =
    'First answer the question directly in one sentence. If the results do not '
    'contain the answer, say so instead of guessing. Then retell the results '
    'one after the other in your own words. Say only what the result itself '
    'says.';

({String system, String user, String grammar}) retellingPrompt(
  String question,
  List<RetoldSource> sources, {
  required String language,
}) {
  final isHindi = language == 'Hindi';
  return (
    system: smallModelInstructions,
    user: [
      sources.map((source) => '[${source.number}] ${source.text}').join('\n'),
      'Question: $question',
      '$_task Write in $language.',
    ].join('\n\n'),
    grammar: answerGrammar(
      retellingGrammar(sources, isHindi: isHindi),
      isHindi: isHindi,
    ),
  );
}
