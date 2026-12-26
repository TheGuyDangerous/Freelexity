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

  test('picking a language in the app sets it in Android', () async {
    final android = AndroidSettings(null);
    final provider = await LocaleProvider.load(syncWithAndroid: true);

    await provider.setLocale(const Locale('hi'));
    await provider.setLocale(null);

    expect(android.writes, ['hi', null]);
  });

  test('takes over a language picked in Android\'s settings', () async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
    final android = AndroidSettings('es');

    final provider = await LocaleProvider.load(syncWithAndroid: true);

    expect(provider.locale, const Locale('es'));
    expect(await saved(), 'es');
    expect(android.writes, isEmpty);
  });

  test('hands a language picked before to Android once', () async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
    final android = AndroidSettings(null);

    final provider = await LocaleProvider.load(syncWithAndroid: true);

    expect(provider.locale, const Locale('fr'));
    expect(android.writes, ['fr']);
  });

  test(
    'follows the phone again when that is picked in Android\'s settings',
    () async {
      final android = AndroidSettings(null);
      await (await LocaleProvider.load(syncWithAndroid: true))
          .setLocale(const Locale('es'));
      android.tag = null;

      final provider = await LocaleProvider.load(syncWithAndroid: true);

      expect(provider.locale, isNull);
      expect(await saved(), isNull);
      expect(android.writes, ['es']);
      expect((await LocaleProvider.load(syncWithAndroid: true)).locale, isNull);
    },
  );
}
