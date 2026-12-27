import 'clean_reply.dart';
import 'cut_off_answer.dart';
import 'question_language.dart';

({String system, String user}) relatedQuestionsPrompt({
  required String question,
  required String summary,
  required int count,
}) => (
  system:
      'You suggest what a curious reader asks next. Write exactly $count '
      'questions, one per line, each at most 12 words. No numbering, no other '
      'text. Never repeat the question that was already asked.',
  user:
      'Someone asked "$question" and read this:\n${_firstPart(summary)}\n\n'
      'Write only the $count questions this reader asks next, one per line, '
      'without answers, in ${languageOf(question)}.',
);

String _firstPart(String summary) =>
    summary.length > 600 ? summary.substring(0, 600) : summary;

final _numbering = RegExp(r'^\s*(?:\d+[.)]|[-*•])?\s*(?:Question:)?\s*');

List<String> readRelatedQuestions(String reply) =>
    withoutCutOffMark(cleanReply(reply))
        .split('\n')
        .map(
          (line) =>
              line.replaceAll('**', '').replaceFirst(_numbering, '').trim(),
        )
        .where((line) => line.endsWith('?') || line.endsWith('？'))
        .toList();
