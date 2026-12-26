// Fails when a widget is handed a hard-coded string instead of one from the
// ARB files, so new UI text cannot skip translation (#7).
//
// It looks for string literals passed straight to the usual text
// parameters. Messages built outside widgets go through L10n.current and
// are covered by their own tests.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Literals that are the same in every language.
const _allowed = {
  // Example values in the local server fields.
  "hintText: 'http://192.168.1.10:11434'",
  "hintText: 'llama3.2:1b'",
};

final _textLiterals = [
  RegExp(
      r'''\b(?:Text|SelectableText|Tooltip)\(\s*(['"])((?:(?!\1)[^\n])*)\1'''),
  RegExp(
      r'''\b(?:hintText|labelText|helperText|errorText|tooltip|label|title|subtitle|semanticsLabel|semanticLabel|msg|message|dialogTitle):\s*(['"])((?:(?!\1)[^\n])*)\1'''),
];

/// Interpolations such as `$count` or `${model.name}`, which are not text.
final _interpolation = RegExp(r'\$(\{[^}]*\}|\w+)');

/// The hard-coded UI strings in [source], as `line: code`.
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

  test('no widget in lib/ shows a hard-coded string', () {
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      // The generated localizations hold the translations themselves.
      if (file.path.contains('app_localizations')) continue;
      for (final hit in hardcodedStrings(file.readAsStringSync())) {
        found.add('${file.path}:$hit');
      }
    }

    expect(found, isEmpty,
        reason: 'Move these strings into lib/l10n/app_en.arb and translate '
            'them in the other ARB files.');
  });
}
