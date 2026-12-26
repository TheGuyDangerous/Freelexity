// Checks the ARB files against each other, so a translation cannot go
// missing, drop a placeholder or quietly stay in English.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';

const _arbDir = 'lib/l10n';
const _template = 'en';

/// Messages that read the same in a language as in English: names and
/// words the language borrows as they are.
const _sameAsEnglish = <String, Set<String>>{
  // Spanish and Hindi use the international unit symbols (KB, MB, GB);
  // copyright notices keep "Copyright". "Normal" is Spanish too.
  'es': {'byteSize', 'licenseCopyright', 'assistantSettingsAnimationNormal'},
  // "Sources" and "Animation" are French words too.
  'fr': {'threadSources', 'licenseCopyright', 'assistantSettingsAnimation'},
  'hi': {'byteSize'},
};

Map<String, dynamic> _readArb(String locale) =>
    jsonDecode(File('$_arbDir/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

/// The message entries of an ARB file, without `@` metadata.
Map<String, String> _messages(Map<String, dynamic> arb) => {
  for (final entry in arb.entries)
    if (!entry.key.startsWith('@')) entry.key: entry.value as String,
};

void main() {
  final locales =
      Directory(_arbDir)
          .listSync()
          .map(
            (file) =>
                RegExp(r'app_(\w+)\.arb$').firstMatch(file.path)?.group(1),
          )
          .whereType<String>()
          .toList()
        ..sort();
  final template = _readArb(_template);
  final english = _messages(template);

  test('there is an ARB file for every supported language and no other', () {
    expect(locales, ['en', 'es', 'fr', 'hi']);
    expect(L10n.supportedLocales.map((locale) => locale.languageCode), [
      'en',
      'es',
      'fr',
      'hi',
    ]);
  });

  test('every English message has a description for translators', () {
    for (final key in english.keys) {
      final meta = template['@$key'];
      expect(meta, isA<Map<String, dynamic>>(), reason: key);
      expect((meta as Map)['description'], isA<String>(), reason: key);
      expect((meta['description'] as String).trim(), isNotEmpty, reason: key);
    }
  });

  test('the English placeholders are all declared, and declared ones used', () {
    for (final MapEntry(:key, :value) in english.entries) {
      final declared =
          ((template['@$key'] as Map)['placeholders'] as Map?)?.keys.toSet() ??
          <String>{};
      expect(placeholdersOf(value), declared, reason: key);
    }
  });

  for (final locale in locales.where((locale) => locale != _template)) {
    group('app_$locale.arb', () {
      final arb = _readArb(locale);
      final messages = _messages(arb);

      test('names its locale', () {
        expect(arb['@@locale'], locale);
      });

      test('has every English message and nothing else', () {
        expect(
          english.keys.toSet().difference(messages.keys.toSet()),
          isEmpty,
          reason: 'missing in app_$locale.arb',
        );
        expect(
          messages.keys.toSet().difference(english.keys.toSet()),
          isEmpty,
          reason: 'not in app_en.arb',
        );
      });

      test('uses the same placeholders as English in every message', () {
        for (final MapEntry(:key, :value) in messages.entries) {
          final englishMessage = english[key];
          if (englishMessage == null) continue;
          expect(
            placeholdersOf(value),
            placeholdersOf(englishMessage),
            reason: '$key in app_$locale.arb',
          );
        }
      });

      test('translates every message', () {
        for (final MapEntry(:key, :value) in messages.entries) {
          expect(value.trim(), isNotEmpty, reason: key);
        }
        final untranslated = {
          for (final MapEntry(:key, :value) in messages.entries)
            if (value == english[key]) key,
        };
        expect(
          untranslated.difference(_sameAsEnglish[locale] ?? {}),
          isEmpty,
          reason: 'still in English in app_$locale.arb',
        );
      });
    });
  }

  group('placeholdersOf', () {
    test('finds simple and plural placeholders, not plural case texts', () {
      expect(placeholdersOf('Hello {name}'), {'name'});
      expect(
        placeholdersOf(
          '{count, plural, =1{one model at {host}} other{{count} models}}',
        ),
        {'count', 'host'},
      );
      expect(placeholdersOf('{kind, select, a{text} other{more text}}'), {
        'kind',
      });
      expect(placeholdersOf('No placeholders here'), isEmpty);
    });
  });
}

/// The placeholder names an ICU message refers to, including those inside
/// plural and select cases (but not the cases' own text).
Set<String> placeholdersOf(String message) {
  final reader = _IcuReader(message)..readMessage();
  expect(
    reader.position,
    message.length,
    reason: 'unbalanced braces in "$message"',
  );
  return reader.names;
}

class _IcuReader {
  _IcuReader(this.text);

  final String text;
  final names = <String>{};
  int position = 0;

  String get _char => text[position];
  bool get _atEnd => position >= text.length;

  /// Plain text and arguments, up to an unmatched `}` or the end.
  void readMessage() {
    while (!_atEnd && _char != '}') {
      if (_char == '{') {
        position++;
        _readArgument();
      } else {
        position++;
      }
    }
  }

  /// `name}` or `name, plural|select, case{message} ...}`.
  void _readArgument() {
    final name = _readWord();
    expect(name, isNotEmpty, reason: 'empty argument in "$text"');
    names.add(name);
    _skipSpaces();
    if (_take('}')) return;
    expect(_take(','), isTrue, reason: 'bad argument "$name" in "$text"');
    _readWord();
    _skipSpaces();
    expect(_take(','), isTrue, reason: 'bad argument "$name" in "$text"');
    while (true) {
      _skipSpaces();
      if (_take('}')) return;
      expect(_atEnd, isFalse, reason: 'unclosed "$name" in "$text"');
      while (!_atEnd && _char != '{') {
        position++;
      }
      expect(_take('{'), isTrue, reason: 'case without text in "$text"');
      readMessage();
      expect(_take('}'), isTrue, reason: 'unclosed case in "$text"');
    }
  }

  String _readWord() {
    _skipSpaces();
    final start = position;
    while (!_atEnd && RegExp(r'\w').hasMatch(_char)) {
      position++;
    }
    return text.substring(start, position);
  }

  void _skipSpaces() {
    while (!_atEnd && _char.trim().isEmpty) {
      position++;
    }
  }

  bool _take(String char) {
    if (_atEnd || _char != char) return false;
    position++;
    return true;
  }
}
