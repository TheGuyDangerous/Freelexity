import '../../models/answer_source.dart';

const String snippetNote =
    'Sources marked [snippet] are only the title and a short text from the '
    'result page of a search engine, not the full page. Use only what they '
    'say, and say so if they do not answer the query.';

String answerContent(List<AnswerSource> sources) {
  final known = sources.where((source) => _textOf(source).isNotEmpty);
  return [
    if (known.any(_isSnippet)) snippetNote,
    for (final source in known) _describe(source),
  ].join('\n');
}

String _describe(AnswerSource source) {
  final mark = _isSnippet(source) ? '[snippet] ' : '';
  return '$mark${source.title} (${source.site}): ${_textOf(source)}';
}

bool _isSnippet(AnswerSource source) => source.content.isEmpty;

String _textOf(AnswerSource source) =>
    _isSnippet(source) ? source.snippet : source.content;
