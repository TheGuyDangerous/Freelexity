import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/android_app_locale.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/android_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<String?> saved() async => (await SharedPreferences.getInstance())
      .getString(LocaleProvider.prefsKey);

  group('AndroidAppLocale', () {
    test('reads the language code of Android\'s per-app language', () async {
      AndroidSettings('es-MX');
      expect(await AndroidAppLocale().read(), 'es');

      AndroidSettings(null);
      expect(await AndroidAppLocale().read(), isNull);
    });

    test('knows nothing where there is no such setting', () async {
      expect(await AndroidAppLocale().read(), isNull);
      expect(await AndroidAppLocale().write('fr'), isFalse);

      AndroidSettings(null, hasSetting: false);
      expect(await AndroidAppLocale().write('fr'), isFalse);

      AndroidSettings(null);
      expect(await AndroidAppLocale().write('fr'), isTrue);
    });
  });

  test('keeps the language where Android has no per-app setting', () async {
    final android = AndroidSettings(null, hasSetting: false);
    await (await LocaleProvider.load(syncWithAndroid: true))
        .setLocale(const Locale('hi'));

    for (var start = 0; start < 2; start++) {
      final provider = await LocaleProvider.load(syncWithAndroid: true);
      expect(provider.locale, const Locale('hi'));
    }
    expect(await saved(), 'hi');
    expect(android.writes.toSet(), {'hi'});
  });

  test('ignores a language the app has no translation for', () async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
    AndroidSettings('de');

    final provider = await LocaleProvider.load(syncWithAndroid: true);

    expect(provider.locale, const Locale('fr'));
  });

  test('the overlay does not touch Android\'s setting', () async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
    final android = AndroidSettings('es');

    final provider = await LocaleProvider.load();

    expect(provider.locale, const Locale('fr'));
    expect(android.writes, isEmpty);
  });
}
