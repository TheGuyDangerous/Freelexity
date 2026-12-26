int blockLength(String code, int start) {
  final arrow = code.indexOf('=>', start);
  final brace = code.indexOf('{', start);
  final isExpression = arrow != -1 && (brace == -1 || arrow < brace);
  final end = isExpression
      ? code.indexOf(';', arrow)
      : _closingBrace(code, brace);
  if (end == -1) return 0;
  return '\n'.allMatches(code.substring(start, end)).length + 1;
}

int _closingBrace(String code, int brace) {
  if (brace == -1) return -1;
  var depth = 0;
  for (var i = brace; i < code.length; i++) {
    if (code[i] == '{') depth++;
    if (code[i] == '}') depth--;
    if (depth == 0) return i;
  }
  return -1;
}
