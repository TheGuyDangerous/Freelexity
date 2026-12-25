// Checks the translations of the Android home screen widgets' strings.
//
// The widgets are drawn by the launcher from Android resources, not by
// Flutter, so their labels live in res/values*/widget_strings.xml instead
// of the ARB files. This keeps them in step with the app's languages.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';

import '../helpers/l10n.dart';

const _res = 'android/app/src/main/res';

/// The `<string>` resources of a widget_strings.xml, by name.
Map<String, String> _strings(String folder) => {
      for (final match in RegExp(r'<string name="(\w+)">([^<]*)</string>')
          .allMatches(
              File('$_res/$folder/widget_strings.xml').readAsStringSync()))
        match.group(1)!: match.group(2)!,
    };

void main() {
  final english = _strings('values');

  test('the English strings are there', () {
    expect(english, isNotEmpty);
    expect(english['widget_search_hint'], 'Ask anything...');
  });

  for (final locale
      in L10n.supportedLocales.where((l) => l.languageCode != 'en')) {
    final language = locale.languageCode;

    group('values-$language/widget_strings.xml', () {
      final translated = _strings('values-$language');

      test('has every widget string and no other', () {
        expect(translated.keys.toSet(), english.keys.toSet());
      });

      test('translates every string', () {
        for (final MapEntry(:key, :value) in translated.entries) {
          expect(value.trim(), isNotEmpty, reason: key);
          expect(value, isNot(english[key]), reason: key);
        }
      });

      test('escapes apostrophes, which aapt rejects otherwise', () {
        for (final MapEntry(:key, :value) in translated.entries) {
          expect(RegExp(r"(?<!\\)'").hasMatch(value), isFalse, reason: key);
        }
      });

      test('uses the app\'s own hint in the search bar widget', () {
        expect(
            translated['widget_search_hint'], stringsFor(language).searchHint);
      });
    });
  }
}
