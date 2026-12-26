import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

abstract final class L10n {
  static const Locale fallbackLocale = Locale('en');

  static final AppLocalizations fallback = lookupAppLocalizations(
    fallbackLocale,
  );

  static const List<LocalizationsDelegate<dynamic>> delegates = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  static const List<Locale> supportedLocales =
      AppLocalizations.supportedLocales;

  static AppLocalizations _current = fallback;

  static AppLocalizations get current => _current;

  @visibleForTesting
  static set current(AppLocalizations strings) => _current = strings;

  static Widget sync(BuildContext context, Widget? child) {
    _current = context.l10n;
    return child ?? const SizedBox.shrink();
  }
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      L10n.fallback;
}
