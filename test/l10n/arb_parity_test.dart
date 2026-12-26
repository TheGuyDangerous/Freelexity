import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/l10n.dart';

import '../helpers/l10n/arb_files.dart';

const _sameAsEnglish = <String, Set<String>>{
  'es': {
    'byteSize',
    'licenseCopyright',
    'assistantSettingsAnimationNormal',
    'onboardingClaude',
  },
  'fr': {
    'threadSources',
    'licenseCopyright',
    'assistantSettingsAnimation',
    'onboardingClaude',
  },
  'hi': {'byteSize', 'onboardingClaude'},
};

void main() {
  final template = readArb(templateLocale);
  final english = messagesOf(template);

  test('there is an ARB file for every supported language and no other', () {
    expect(arbLocales, ['en', 'es', 'fr', 'hi']);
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

  for (final locale in arbLocales.where((locale) => locale != templateLocale)) {
    group('app_$locale.arb', () {
      final arb = readArb(locale);
      final messages = messagesOf(arb);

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
}
