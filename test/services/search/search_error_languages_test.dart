import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n/l10n.dart';
import '../../helpers/search/search_failures.dart';

import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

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
          contains(searchFailures[i].provider.shortLabel),
          reason: '${searchFailures[i].runtimeType} in ${locale.languageCode}',
        );
      }
    }
  });

  test('a message follows the language chosen after the failure', () {
    const failure = SearchHttpException(SearchProviderType.google, 503);
    useLocale('es');
    expect(
      failure.userMessage,
      'Google Search devolvió un error (503). Inténtalo de nuevo.',
    );
    useLocale('fr');
    expect(
      failure.userMessage,
      'Google Search a renvoyé une erreur (503). Réessayez.',
    );
  });
}
