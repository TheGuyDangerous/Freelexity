import '../l10n/l10n.dart';
import 'audio_helpers.dart';

abstract final class SearchLanguage {
  static String code([AppLocalizations? strings]) =>
      (strings ?? L10n.current).localeName.split(RegExp('[-_]')).first;

  static String acceptLanguage([AppLocalizations? strings]) {
    final language = code(strings);
    final tag = ttsLanguageFor(strings ?? L10n.current);
    if (language == 'en') return '$tag,en;q=0.9';
    return '$tag,$language;q=0.9,en;q=0.8';
  }
}
