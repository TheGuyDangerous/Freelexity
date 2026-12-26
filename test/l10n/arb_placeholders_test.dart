import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n/arb_files.dart';
import '../helpers/l10n/icu_reader.dart';

void main() {
  final template = readArb(templateLocale);
  final english = messagesOf(template);

  test('the English placeholders are all declared, and declared ones used', () {
    for (final MapEntry(:key, :value) in english.entries) {
      final declared =
          ((template['@$key'] as Map)['placeholders'] as Map?)?.keys.toSet() ??
          <String>{};
      expect(placeholdersOf(value), declared, reason: key);
    }
  });

  for (final locale in arbLocales.where((locale) => locale != templateLocale)) {
    final messages = messagesOf(readArb(locale));

    test(
      'app_$locale.arb uses the same placeholders as English in every message',
      () {
        for (final MapEntry(:key, :value) in messages.entries) {
          final englishMessage = english[key];
          if (englishMessage == null) continue;
          expect(
            placeholdersOf(value),
            placeholdersOf(englishMessage),
            reason: '$key in app_$locale.arb',
          );
        }
      },
    );
  }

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
}
