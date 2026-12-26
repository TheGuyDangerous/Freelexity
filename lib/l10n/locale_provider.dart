import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'android_app_locale.dart';
import 'l10n.dart';

class LocaleProvider extends ChangeNotifier {
  LocaleProvider([Locale? locale, AndroidAppLocale? android])
    : _locale = _supported(locale?.languageCode),
      _android = android ?? AndroidAppLocale();

  final AndroidAppLocale _android;

  static const String prefsKey = 'appLocale';

  static const String androidPrefsKey = 'appLocaleInAndroid';

  Locale? _locale;

  Locale? get locale => _locale;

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
