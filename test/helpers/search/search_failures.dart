import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_exceptions.dart';

const searchFailures = <SearchException>[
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
