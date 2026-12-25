import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';

/// The language the user picked in settings, or none to follow the phone.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider([Locale? locale]) : _locale = _supported(locale?.languageCode);

  /// The SharedPreferences key; it holds a language code such as `es`.
  static const String prefsKey = 'appLocale';

  Locale? _locale;

  /// The chosen language, or null to show the app in the phone's language.
  Locale? get locale => _locale;

  /// Reads the saved choice. A saved language the app does not have (any
  /// more) counts as no choice.
  static Future<LocaleProvider> load() async {
    final prefs = await SharedPreferences.getInstance();
    return LocaleProvider(_supported(prefs.getString(prefsKey)));
  }

  /// Shows the app in [locale] from now on, or in the phone's language when
  /// it is null, and remembers the choice.
  Future<void> setLocale(Locale? locale) async {
    final supported = _supported(locale?.languageCode);
    if (locale != null && supported == null) {
      throw ArgumentError.value(locale, 'locale', 'not a supported language');
    }
    if (supported == _locale) return;
    _locale = supported;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    if (supported == null) {
      await prefs.remove(prefsKey);
    } else {
      await prefs.setString(prefsKey, supported.languageCode);
    }
  }

  static Locale? _supported(String? languageCode) {
    for (final locale in L10n.supportedLocales) {
      if (locale.languageCode == languageCode) return locale;
    }
    return null;
  }

  static LocaleProvider of(BuildContext context) =>
      Provider.of<LocaleProvider>(context, listen: false);
}
