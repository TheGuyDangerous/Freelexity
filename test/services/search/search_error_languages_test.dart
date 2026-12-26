import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/search/search_failures.dart';

void main() {
  test('every message is in the app language', () {
    final english = [for (final failure in searchFailures) failure.userMessage];
    expect(english.toSet(), hasLength(searchFailures.length));

    for (final locale in translatedLocales) {
      useLocale(locale.languageCode);
      final translated = [
        for (final failure in searchFailures) failure.userMessage,
      ];
      expect(
        translated.toSet(),
        hasLength(searchFailures.length),
        reason: locale.languageCode,
      );
      for (var i = 0; i < searchFailures.length; i++) {
        expect(
          translated[i],
          isNot(english[i]),
          reason: '${searchFailures[i].runtimeType} in ${locale.languageCode}',
        );
        expect(
          translated[i],
          contains(searchFailures[i].provider.label),
          reason: '${searchFailures[i].runtimeType} in ${locale.languageCode}',
        );
      }
    }
  });

  test('a message follows the language chosen after the failure', () {
    const failure = SearchLayoutException(SearchProviderType.google);
    useLocale('es');
    expect(failure.userMessage, startsWith('Google ha cambiado'));
    useLocale('fr');
    expect(failure.userMessage, startsWith('Google a changé'));
  });
}
