const _allowed = {
  "hintText: 'http://192.168.1.10:11434'",
  "hintText: 'llama3.2:1b'",
  "Text('ElevenLabs'",
};

final _textLiterals = [
  RegExp(
    r'''\b(?:Text|SelectableText|Tooltip)\(\s*(['"])((?:(?!\1)[^\n])*)\1''',
  ),
  RegExp(
    r'''\b(?:SummarizationException|ImageQueryException|'''
    r'''ImagePickException|ModelDownloadException|AnswerEngineException|'''
    r'''AnswerEngineNotConfiguredException|ConnectionTestResult)\('''
    r'''[^;]*?(['"])((?:(?!\1)[^\n])*)\1''',
  ),
  RegExp(
    r'''\b(?:hintText|labelText|helperText|errorText|tooltip|label|title|subtitle|semanticsLabel|semanticLabel|msg|message|dialogTitle):\s*(['"])((?:(?!\1)[^\n])*)\1''',
  ),
];

final _interpolation = RegExp(r'\$(\{[^}]*\}|\w+)');

List<String> hardcodedStrings(String source) {
  final found = <String>[];
  for (final pattern in _textLiterals) {
    for (final match in pattern.allMatches(source)) {
      final text = match.group(2)!.replaceAll(_interpolation, '');
      if (!RegExp('[A-Za-z]').hasMatch(text)) continue;
      final code = match.group(0)!.replaceAll(RegExp(r'\s+'), ' ');
      if (_allowed.contains(code)) continue;
      final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
      found.add('$line: $code');
    }
  }
  return found;
}
