import '../models/search_result.dart';

export '../models/search_result.dart';

/// A web search backend. [SearchService] talks to every backend through this
/// interface, so Brave and Google return results in the same shape and fail
/// with the same [SearchException] types.
abstract interface class SearchProvider {
  SearchProviderType get type;

  /// Up to [maxResults] web results for [query].
  ///
  /// Throws a [SearchException] when the provider cannot answer.
  Future<List<SearchResult>> search(String query, {int maxResults = 5});

  /// Up to [maxResults] image results for [query].
  ///
  /// Throws a [SearchException] when the provider cannot answer.
  Future<List<ImageResult>> searchImages(String query, {int maxResults = 5});
}

/// Why Google answered with an interstitial page instead of results.
enum SearchBlockReason {
  /// The "/sorry/" page asking to solve a reCAPTCHA.
  captcha,

  /// "Our systems have detected unusual traffic" / "automated queries".
  unusualTraffic,

  /// The cookie consent page shown in the EU and UK.
  consent,

  /// Google wants a full browser: the "enable JavaScript" redirect or the
  /// "your browser is not supported anymore" page.
  unsupportedClient,
}

/// A search failure with a message that can be shown to the user as is.
sealed class SearchException implements Exception {
  const SearchException(this.provider);

  final SearchProviderType provider;

  /// A short, friendly explanation with a next step for the user.
  String get userMessage;

  @override
  String toString() => '$runtimeType(${provider.name}): $userMessage';
}

/// The provider needs an API key and none is saved.
final class SearchMissingApiKeyException extends SearchException {
  const SearchMissingApiKeyException(super.provider);

  @override
  String get userMessage =>
      'Add your ${provider.label} API key in Settings, or choose Google as '
      'the search provider.';
}

/// The provider rejected the saved API key.
final class SearchInvalidApiKeyException extends SearchException {
  const SearchInvalidApiKeyException(super.provider, {this.statusCode});

  final int? statusCode;

  @override
  String get userMessage =>
      '${provider.label} rejected your API key. Check it in Settings.';
}

/// Too many requests, even after waiting and retrying.
final class SearchRateLimitException extends SearchException {
  const SearchRateLimitException(super.provider);

  @override
  String get userMessage => switch (provider) {
        SearchProviderType.google =>
          'Google is limiting searches right now. Wait a minute and try '
              'again, or switch to Brave Search in Settings.',
        SearchProviderType.brave =>
          'Brave Search rate limit reached. Wait a moment and try again.',
      };
}

/// Google served a CAPTCHA, consent or other interstitial page.
final class SearchBlockedException extends SearchException {
  const SearchBlockedException(super.provider, this.reason);

  final SearchBlockReason reason;

  @override
  String get userMessage => switch (reason) {
        SearchBlockReason.captcha =>
          'Google wants to check that you are not a robot (CAPTCHA), which '
              'Freelexity cannot do for you. Try again later or switch to '
              'Brave Search in Settings.',
        SearchBlockReason.unusualTraffic =>
          'Google has paused searches from your network because of unusual '
              'traffic. Try again later or switch to Brave Search in Settings.',
        SearchBlockReason.consent =>
          'Google is asking for cookie consent, which Freelexity cannot give '
              'for you. Switch to Brave Search in Settings to keep searching.',
        SearchBlockReason.unsupportedClient =>
          'Google only shows results to full web browsers right now. Switch to '
              'Brave Search in Settings to keep searching.',
      };
}

/// The provider answered with an unexpected HTTP status.
final class SearchHttpException extends SearchException {
  const SearchHttpException(super.provider, this.statusCode);

  final int statusCode;

  @override
  String get userMessage =>
      '${provider.label} returned an error ($statusCode). Please try again.';
}

/// The provider could not be reached (offline, DNS, timeout).
final class SearchNetworkException extends SearchException {
  const SearchNetworkException(super.provider, [this.cause]);

  final Object? cause;

  @override
  String get userMessage =>
      'Could not reach ${provider.label}. Check your internet connection and '
      'try again.';
}

/// The provider answered, but not in a format we understand.
final class SearchResponseException extends SearchException {
  const SearchResponseException(super.provider, [this.cause]);

  final Object? cause;

  @override
  String get userMessage =>
      '${provider.label} sent a response Freelexity could not read. Please '
      'try again.';
}
