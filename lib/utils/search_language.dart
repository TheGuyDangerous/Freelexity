import '../l10n/l10n.dart';

abstract final class SearchLanguage {
  static String code([AppLocalizations? strings]) =>
      (strings ?? L10n.current).localeName.split(RegExp('[-_]')).first;
}
