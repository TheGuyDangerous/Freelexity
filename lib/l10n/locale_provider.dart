import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'android_app_locale.dart';
import 'l10n.dart';

/// The language the user picked in settings, or none to follow the phone.
///
/// On Android 13 and later the same choice is the app's language in
/// Android's settings: picking one here sets it there, and a language
/// picked there is taken over the next time the app starts.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider([Locale? locale, AndroidAppLocale? android])
      : _locale = _supported(locale?.languageCode),
        _android = android ?? AndroidAppLocale();

  final AndroidAppLocale _android;

  /// The SharedPreferences key; it holds a language code such as `es`.
  static const String prefsKey = 'appLocale';

  static const String androidPrefsKey = 'appLocaleInAndroid';

  Locale? _locale;

  /// The chosen language, or null to show the app in the phone's language.
  Locale? get locale => _locale;

  /// Reads the saved choice. A saved language the app does not have (any
  /// more) counts as no choice.
  ///
  /// When [syncWithAndroid] is set, a choice made for the app in Android's
  /// settings since then wins over the saved one: a language, or the
  /// phone's language. A saved one Android does not know yet is handed to
  /// it.
  static Future<LocaleProvider> load({
    bool syncWithAndroid = false,
    AndroidAppLocale? android,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final system = android ?? AndroidAppLocale();
    var saved = _supported(prefs.getString(prefsKey));
    if (syncWithAndroid) {
      final inAndroid = await system.read();
      final picked = _supported(inAndroid);
      final handed = prefs.getString(androidPrefsKey);
      if (picked != null) {
        if (picked != saved) {
          // Changed in Android's settings while the app was closed.
          saved = picked;
          await prefs.setString(prefsKey, picked.languageCode);
        }
        if (handed != picked.languageCode) {
          await prefs.setString(androidPrefsKey, picked.languageCode);
        }
      } else if (inAndroid == null && saved != null) {
        if (handed == saved.languageCode) {
          saved = null;
          await prefs.remove(prefsKey);
          await prefs.remove(androidPrefsKey);
        } else if (await system.write(saved.languageCode)) {
          await prefs.setString(androidPrefsKey, saved.languageCode);
        }
      }
    }
    return LocaleProvider(saved, system);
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
    if (await _android.write(supported?.languageCode)) {
      if (supported == null) {
        await prefs.remove(androidPrefsKey);
      } else {
        await prefs.setString(androidPrefsKey, supported.languageCode);
      }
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
