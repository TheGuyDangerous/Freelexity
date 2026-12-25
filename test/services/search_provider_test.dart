import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_provider.dart';

void main() {
  group('SearchException messages', () {
    test('every block reason has its own message pointing to Brave', () {
      final messages = {
        for (final reason in SearchBlockReason.values)
          reason: SearchBlockedException(SearchProviderType.google, reason)
              .userMessage,
      };

      expect(messages.values.toSet(), hasLength(SearchBlockReason.values.length));
      expect(messages[SearchBlockReason.captcha], contains('CAPTCHA'));
      expect(messages[SearchBlockReason.unusualTraffic], contains('unusual traffic'));
      expect(messages[SearchBlockReason.consent], contains('cookie consent'));
      expect(messages[SearchBlockReason.unsupportedClient], contains('full web browsers'));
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
        const SearchMissingApiKeyException(SearchProviderType.brave).userMessage,
        contains('Brave Search API key'),
      );
      expect(
        const SearchInvalidApiKeyException(SearchProviderType.brave).userMessage,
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
