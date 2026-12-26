import '../l10n/l10n.dart';
import 'audio_helpers.dart';

/// The language the app is shown in, in the forms search providers take,
/// so results lean towards the user's language.
abstract final class SearchLanguage {
  /// The language code, such as `es`.
  static String code([AppLocalizations? strings]) =>
      (strings ?? L10n.current).localeName.split(RegExp('[-_]')).first;

  /// An `Accept-Language` header value: the app's language in its most
  /// common region first, then English, for example `es-ES,es;q=0.9,en;q=0.8`.
  static String acceptLanguage([AppLocalizations? strings]) {
    final language = code(strings);
    final tag = ttsLanguageFor(strings ?? L10n.current);
    if (language == 'en') return '$tag,en;q=0.9';
    return '$tag,$language;q=0.9,en;q=0.8';
  }
}
