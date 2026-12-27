import '../../l10n/l10n.dart';
import '../../models/search_result.dart';
import '../../utils/constants.dart';

class SearchCancelledException implements Exception {
  const SearchCancelledException();
}

sealed class SearchException implements Exception {
  const SearchException(this.provider);

  final SearchProviderType provider;

  String get userMessage;

  @override
  String toString() => '$runtimeType(${provider.name}): $userMessage';
}

final class SearchNetworkException extends SearchException {
  const SearchNetworkException(super.provider);

  @override
  String get userMessage => L10n.current.searchUnreachable(provider.label);
}

final class SearchNothingFoundException extends SearchException {
  const SearchNothingFoundException(super.provider);

  @override
  String get userMessage => L10n.current.searchNoResults;
}

final class SearchLayoutException extends SearchException {
  const SearchLayoutException(super.provider);

  @override
  String get userMessage =>
      L10n.current.searchLayoutChanged(provider.label, AppConstants.appName);
}

final class SearchCheckNeededException extends SearchException {
  const SearchCheckNeededException(super.provider);

  @override
  String get userMessage =>
      L10n.current.searchCheckNeeded(provider.label, AppConstants.appName);
}

final class SearchCheckLeftException extends SearchException {
  const SearchCheckLeftException(super.provider);

  @override
  String get userMessage => L10n.current.searchCheckLeft(provider.label);
}
