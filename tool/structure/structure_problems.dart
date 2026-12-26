import 'dart:convert';

import 'block_length.dart';
import 'source_tokens.dart';

const int maxFileLines = 100;
const int maxBuildLines = 50;

final RegExp _widget = RegExp(
  r'^(?:abstract |final |base |sealed )*class (\w+)(?:<[^{]*>)? extends (?:Stateless|Stateful|Inherited|Consumer|HookWidget)\w*',
  multiLine: true,
);
final RegExp _widgetMethod = RegExp(
  r'^\s+(?:static )?(?:Widget|List<Widget>|PreferredSizeWidget)\??\s+(_?\w+)\s*\(',
  multiLine: true,
);
final RegExp _build = RegExp(r'^\s+Widget build\s*\(', multiLine: true);
final RegExp _part = RegExp(r'''^part (of )?['"\w]''', multiLine: true);

List<String> structureProblems(String name, String source) {
  final code = withoutStringsAndComments(source);
  final lines = const LineSplitter().convert(source).length;
  final comments = commentsIn(source).length;
  return [
    if (lines > maxFileLines) '$lines lines',
    if (name.startsWith('lib/')) ..._widgetProblems(code),
    if (_part.hasMatch(source)) 'uses part files',
    if (comments > 0) '$comments comments',
  ];
}

Iterable<String> _widgetProblems(String code) sync* {
  final widgets = _widget.allMatches(code).map((match) => match[1]).toList();
  if (widgets.length > 1) {
    yield '${widgets.length} widgets: ${widgets.join(', ')}';
  }
  for (final match in _widgetMethod.allMatches(code)) {
    if (match[1] != 'build') yield 'method ${match[1]}() returns a widget';
  }
  for (final match in _build.allMatches(code)) {
    final lines = blockLength(code, match.start + 1);
    if (lines > maxBuildLines) yield 'build method of $lines lines';
  }
}
