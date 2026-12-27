import '../../models/answer_source.dart';

String answerContent(List<AnswerSource> sources) => [
  for (final (index, source) in sources.indexed)
    if (_textOf(source).isNotEmpty)
      '[${index + 1}] ${source.title} (${source.site}): ${_textOf(source)}',
].join('\n');

String _textOf(AnswerSource source) =>
    source.content.isEmpty ? source.snippet : source.content;
