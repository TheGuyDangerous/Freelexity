import '../../models/answer_source.dart';
import '../../utils/words.dart';

const int _shortestText = 25;

final RegExp _date = RegExp(r'^(\p{N}[^—]{3,20}) — ', unicode: true);
final RegExp _end = RegExp(r'\s*(\.\.\.|…)$');

String answerContent(List<AnswerSource> sources) => [
  for (final (index, source) in sources.indexed)
    if (_isUseful(source)) '[${index + 1}] ${_describe(source)}',
].join('\n');

String _describe(AnswerSource source) {
  final text = _textOf(source);
  final date = _date.firstMatch(text)?[1];
  final origin = date == null ? source.site : '${source.site}, $date';
  return '${source.title.replaceAll('):', ')')} ($origin): '
      '${text.replaceFirst(_date, '').replaceFirst(_end, '')}';
}

bool _isUseful(AnswerSource source) {
  final text = _textOf(source);
  if (text.length < _shortestText) return false;
  final title = wordsOf(source.title).join(' ');
  return !title.contains(wordsOf(text).join(' '));
}

String _textOf(AnswerSource source) =>
    (source.content.isEmpty ? source.snippet : source.content).replaceAll(
      '\n',
      ' ',
    );
