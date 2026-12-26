import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_provider.dart';

import '../helpers/l10n.dart';

/// One failure of every kind, and every reason Google blocks a search.
const _failures = <SearchException>[
  SearchMissingApiKeyException(SearchProviderType.brave),
  SearchInvalidApiKeyException(SearchProviderType.brave),
  SearchRateLimitException(SearchProviderType.google),
  SearchRateLimitException(SearchProviderType.brave),
  SearchBlockedException(SearchProviderType.google, SearchBlockReason.captcha),
  SearchBlockedException(
    SearchProviderType.google,
    SearchBlockReason.unusualTraffic,
  ),
  SearchBlockedException(SearchProviderType.google, SearchBlockReason.consent),
  SearchBlockedException(
    SearchProviderType.google,
    SearchBlockReason.unsupportedClient,
  ),
  SearchHttpException(SearchProviderType.google, 503),
  SearchNetworkException(SearchProviderType.google),
  SearchResponseException(SearchProviderType.brave),
];

void main() {
  group('SearchException messages', () {
    test('every block reason has its own message pointing to Brave', () {
      final messages = {
        for (final reason in SearchBlockReason.values)
          reason: SearchBlockedException(
            SearchProviderType.google,
            reason,
          ).userMessage,
      };

      expect(
        messages.values.toSet(),
        hasLength(SearchBlockReason.values.length),
      );
      expect(messages[SearchBlockReason.captcha], contains('CAPTCHA'));
      expect(
        messages[SearchBlockReason.unusualTraffic],
        contains('unusual traffic'),
      );
      expect(messages[SearchBlockReason.consent], contains('cookie consent'));
      expect(
        messages[SearchBlockReason.unsupportedClient],
        contains('full web browsers'),
      );
      for (final message in messages.values) {
        expect(message, contains('Brave Search'));
      }
    });

    test('rate limits are worded per provider', () {
      expect(
        const SearchRateLimitException(SearchProviderType.google).userMessage,
        contains('switch to Brave Search'),
      );
      expect(
        const SearchRateLimitException(SearchProviderType.brave).userMessage,
        startsWith('Brave Search rate limit'),
      );
    });

    test('messages name the provider that failed', () {
      expect(
        const SearchMissingApiKeyException(SearchProviderType.brave)
            .userMessage,
        contains('Brave Search API key'),
      );
      expect(
        const SearchInvalidApiKeyException(SearchProviderType.brave)
            .userMessage,
        startsWith('Brave Search rejected your API key'),
      );
      expect(
        const SearchHttpException(SearchProviderType.google, 503).userMessage,
        'Google Search returned an error (503). Please try again.',
      );
      expect(
        const SearchNetworkException(SearchProviderType.google).userMessage,
        startsWith('Could not reach Google Search'),
      );
      expect(
        const SearchResponseException(SearchProviderType.brave).userMessage,
        startsWith('Brave Search sent a response'),
      );
    });

    test('every message is in the app language', () {
      final english = [for (final failure in _failures) failure.userMessage];
      expect(english.toSet(), hasLength(_failures.length));

      for (final locale in translatedLocales) {
        useLocale(locale.languageCode);
        final translated = [
          for (final failure in _failures) failure.userMessage,
        ];
        expect(
          translated.toSet(),
          hasLength(_failures.length),
          reason: locale.languageCode,
        );
        for (var i = 0; i < _failures.length; i++) {
          expect(
            translated[i],
            isNot(english[i]),
            reason: '${_failures[i].runtimeType} in ${locale.languageCode}',
          );
          // Product names stay as they are.
          expect(
            translated[i],
            contains(_failures[i].provider.shortLabel),
            reason: '${_failures[i].runtimeType} in ${locale.languageCode}',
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

    test('toString carries the type and provider for logs', () {
      expect(
        const SearchBlockedException(
          SearchProviderType.google,
          SearchBlockReason.captcha,
        ).toString(),
        startsWith('SearchBlockedException(google)'),
      );
    });
  });
}
