List<String> nonDirectionalLayout(String source) {
  final found = <String>[];
  void check(RegExp pattern, {bool Function(String match)? allow}) {
    for (final match in pattern.allMatches(source)) {
      final code = match.group(0)!;
      if (allow != null && allow(code)) continue;
      final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
      found.add('$line: ${code.replaceAll(RegExp(r'\s+'), ' ')}');
    }
  }

  check(RegExp(r'EdgeInsets\.only\([^)]*\b(left|right)\s*:[^)]*\)'));
  check(RegExp(r'EdgeInsets\.fromLTRB\('));
  check(
    RegExp(
      r'\bAlignment\.(centerLeft|centerRight|topLeft|topRight|'
      r'bottomLeft|bottomRight)\b',
    ),
  );
  check(RegExp(r'TextAlign\.(left|right)\b'));
  check(
    RegExp(r'\bPositioned\([^)]*\b(left|right)\s*:[^)]*\)'),
    allow: (code) =>
        RegExp(r'\bleft\s*:\s*0\s*,').hasMatch(code) &&
        RegExp(r'\bright\s*:\s*0\s*,').hasMatch(code),
  );
  return found;
}
