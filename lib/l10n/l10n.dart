import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';
import 'app_strings_sync.dart';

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

  static AppLocalizations current = fallback;

  static TransitionBuilder get sync =>
      (context, child) =>
          AppStringsSync(child: child ?? const SizedBox.shrink());
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      L10n.fallback;
}
