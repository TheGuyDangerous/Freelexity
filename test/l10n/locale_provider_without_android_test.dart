import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/platform/android_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<String?> saved() async => (await SharedPreferences.getInstance())
      .getString(LocaleProvider.prefsKey);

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
