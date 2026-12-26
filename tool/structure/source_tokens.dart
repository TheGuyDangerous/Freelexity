final RegExp _token = RegExp(
  [
    r"r?'''.*?'''",
    r'r?""".*?"""',
    r"r'[^'\n]*'",
    r'r"[^"\n]*"',
    r"'(?:\\.|[^'\\\n])*'",
    r'"(?:\\.|[^"\\\n])*"',
    r'//[^\n]*',
    r'/\*.*?\*/',
  ].join('|'),
  dotAll: true,
);

final RegExp _directive = RegExp(
  r'^//\s*(ignore|ignore_for_file|coverage|dart format|@dart)\b',
);

String withoutStringsAndComments(String source) => source.replaceAllMapped(
  _token,
  (match) => match[0]!.replaceAll(RegExp(r'[^\n]'), ' '),
);

Iterable<String> commentsIn(String source) => _token
    .allMatches(source)
    .map((match) => match[0]!)
    .where((token) => token.startsWith('//') || token.startsWith('/*'))
    .where((token) => !_directive.hasMatch(token));
