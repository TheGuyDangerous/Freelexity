import 'retold_source.dart';

const int _fewParagraphs = 3;
const int _manyParagraphs = 4;
const int _manySources = 7;

String retellingGrammar(List<RetoldSource> sources, {required bool isHindi}) {
  final count = sources.length < _manySources
      ? _fewParagraphs
      : _manyParagraphs;
  final paragraphs = List.generate(count, (_) => <String>[]);
  for (final (index, source) in sources.indexed) {
    final more = source.sentences > 1 ? ' (" " told)?' : '';
    paragraphs[index * count ~/ sources.length].add(
      '${_mark(source)} told$more',
    );
  }
  final rest = paragraphs.map((told) => ' "\\n\\n" ${told.join(' " " ')}');
  final first = isHindi ? '(${sources.map(_mark).join(' | ')}) ' : '';
  return 'root ::= ${first}told${rest.join()}\n'
      'told ::= first sign{0,24} [,;:]? (" " word){3,45} [.!\\u0964]';
}

String _mark(RetoldSource source) => '"[${source.number}] "';
