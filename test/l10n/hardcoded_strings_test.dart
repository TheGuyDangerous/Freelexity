import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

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

void main() {
  test('finds literal text, labels and toasts, but not localized ones', () {
    expect(hardcodedStrings("Text('Hello')"), ["1: Text('Hello'"]);
    expect(hardcodedStrings('const Text(\n  "Hello there",\n)'), hasLength(1));
    expect(hardcodedStrings("hintText: 'Ask anything...'"), hasLength(1));
    expect(hardcodedStrings("msg: 'Saved'"), hasLength(1));
    expect(hardcodedStrings('Text(context.l10n.threadTitle)'), isEmpty);
    expect(hardcodedStrings("Text('\$count')"), isEmpty);
    expect(hardcodedStrings('Text(model.name)'), isEmpty);
    expect(hardcodedStrings("hintText: 'llama3.2:1b'"), isEmpty);
  });

  test('finds hard-coded messages of errors the user sees', () {
    expect(
      hardcodedStrings("throw const SummarizationException('Model offline');"),
      hasLength(1),
    );
    expect(
      hardcodedStrings(
        "throw ImageQueryException(\n  'Could not read the photo');",
      ),
      hasLength(1),
    );
    expect(
      hardcodedStrings(
        "ConnectionTestResult(success: false, message: 'Failed');",
      ),
      isNotEmpty,
    );
    expect(
      hardcodedStrings('throw SummarizationException(L10n.current.groqNoKey);'),
      isEmpty,
    );
    expect(
      hardcodedStrings("throw StateError('No model is loaded.');"),
      isEmpty,
      reason: 'an internal error, never shown as it is',
    );
  });

  test('no widget in lib/ shows a hard-coded string', () {
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      if (file.path.contains('app_localizations')) continue;
      for (final hit in hardcodedStrings(file.readAsStringSync())) {
        found.add('${file.path}:$hit');
      }
    }

    expect(
      found,
      isEmpty,
      reason:
          'Move these strings into lib/l10n/app_en.arb and translate '
          'them in the other ARB files.',
    );
  });
}
