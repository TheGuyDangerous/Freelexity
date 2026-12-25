import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// The app's languages and the strings for code outside the widget tree.
///
/// Widgets read their strings with `context.l10n`. Services, view models and
/// controllers build user-facing messages (errors, snack bars, toasts)
/// without a [BuildContext], so they read [L10n.current], which [sync] keeps
/// in step with the language the app is shown in.
abstract final class L10n {
  /// The language used when nothing else applies: before the first frame,
  /// and in widget tests that pump a bare MaterialApp.
  static const Locale fallbackLocale = Locale('en');

  static final AppLocalizations fallback =
      lookupAppLocalizations(fallbackLocale);

  /// The app's strings plus Material's own (dialog buttons, tooltips, date
  /// pickers) and the text direction for each language.
  static const List<LocalizationsDelegate<dynamic>> delegates = [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// The languages there are ARB files for, English first.
  static const List<Locale> supportedLocales =
      AppLocalizations.supportedLocales;

  static AppLocalizations _current = fallback;

  /// The strings in the language the app is shown in right now.
  static AppLocalizations get current => _current;

  /// Replaces [current]; for tests of code that reads it.
  @visibleForTesting
  static set current(AppLocalizations strings) => _current = strings;

  /// A `MaterialApp.builder` that points [current] at the language
  /// MaterialApp resolved. It runs again whenever that language changes.
  static Widget sync(BuildContext context, Widget? child) {
    _current = context.l10n;
    return child ?? const SizedBox.shrink();
  }
}

extension L10nContext on BuildContext {
  /// The app's strings for this part of the tree, in English when no
  /// [AppLocalizations] is above it (as Material does for its own strings).
  AppLocalizations get l10n =>
      Localizations.of<AppLocalizations>(this, AppLocalizations) ??
      L10n.fallback;
}
