import '../l10n/l10n.dart';
import '../models/search_result.dart';
import '../utils/constants.dart';

export '../models/search_result.dart';

abstract interface class SearchProvider {
  SearchProviderType get type;

  Future<List<SearchResult>> search(String query, {int maxResults = 5});

  Future<List<ImageResult>> searchImages(String query, {int maxResults = 5});
}

enum SearchBlockReason { captcha, unusualTraffic, consent, unsupportedClient }

sealed class SearchException implements Exception {
  const SearchException(this.provider);

  final SearchProviderType provider;

  String get userMessage;

  @override
  String toString() => '$runtimeType(${provider.name}): $userMessage';
}

final class SearchMissingApiKeyException extends SearchException {
  const SearchMissingApiKeyException(super.provider);

  @override
  String get userMessage => L10n.current.searchMissingApiKey(provider.label);
}

final class SearchInvalidApiKeyException extends SearchException {
  const SearchInvalidApiKeyException(super.provider, {this.statusCode});

  final int? statusCode;

  @override
  String get userMessage => L10n.current.searchInvalidApiKey(provider.label);
}

final class SearchRateLimitException extends SearchException {
  const SearchRateLimitException(super.provider);

  @override
  String get userMessage => switch (provider) {
    SearchProviderType.google => L10n.current.searchGoogleRateLimited,
    SearchProviderType.brave => L10n.current.searchBraveRateLimited,
  };
}

final class SearchBlockedException extends SearchException {
  const SearchBlockedException(super.provider, this.reason);

  final SearchBlockReason reason;

  @override
  String get userMessage => switch (reason) {
    SearchBlockReason.captcha => L10n.current.searchBlockedCaptcha(
      AppConstants.appName,
    ),
    SearchBlockReason.unusualTraffic =>
      L10n.current.searchBlockedUnusualTraffic,
    SearchBlockReason.consent => L10n.current.searchBlockedConsent(
      AppConstants.appName,
    ),
    SearchBlockReason.unsupportedClient =>
      L10n.current.searchBlockedUnsupportedClient,
  };
}

final class SearchHttpException extends SearchException {
  const SearchHttpException(super.provider, this.statusCode);

  final int statusCode;

  @override
  String get userMessage =>
      L10n.current.searchHttpError(provider.label, '$statusCode');
}

final class SearchNetworkException extends SearchException {
  const SearchNetworkException(super.provider, [this.cause]);

  final Object? cause;

  @override
  String get userMessage => L10n.current.searchUnreachable(provider.label);
}

final class SearchResponseException extends SearchException {
  const SearchResponseException(super.provider, [this.cause]);

  final Object? cause;

  @override
  String get userMessage =>
      L10n.current.searchUnreadable(provider.label, AppConstants.appName);
}
