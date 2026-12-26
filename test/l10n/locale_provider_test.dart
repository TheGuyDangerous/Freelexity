import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<String?> saved() async => (await SharedPreferences.getInstance())
      .getString(LocaleProvider.prefsKey);

  test('follows the phone until a language is picked', () async {
    final provider = await LocaleProvider.load();

    expect(provider.locale, isNull);
  });

  test('remembers the picked language across restarts', () async {
    final provider = await LocaleProvider.load();
    await provider.setLocale(const Locale('hi'));

    expect(await saved(), 'hi');
    final restarted = await LocaleProvider.load();
    expect(restarted.locale, const Locale('hi'));
  });

  test('going back to the system default forgets the choice', () async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
    final provider = await LocaleProvider.load();
    expect(provider.locale, const Locale('fr'));

    await provider.setLocale(null);

    expect(provider.locale, isNull);
    expect(await saved(), isNull);
    expect((await LocaleProvider.load()).locale, isNull);
  });

  test('keeps only the language of a regional locale', () async {
    final provider = await LocaleProvider.load();
    await provider.setLocale(const Locale('es', 'MX'));

    expect(provider.locale, const Locale('es'));
    expect(await saved(), 'es');
  });

  test('notifies listeners only when the language changes', () async {
    final provider = LocaleProvider();
    var notified = 0;
    provider.addListener(() => notified++);

    await provider.setLocale(const Locale('es'));
    await provider.setLocale(const Locale('es'));
    await provider.setLocale(null);

    expect(notified, 2);
  });

  test('ignores a saved language the app does not have', () async {
    SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'de'});

    expect((await LocaleProvider.load()).locale, isNull);
  });

  test('refuses to switch to a language the app does not have', () async {
    final provider = LocaleProvider(const Locale('fr'));

    await expectLater(
      provider.setLocale(const Locale('de')),
      throwsArgumentError,
    );
    expect(provider.locale, const Locale('fr'));
    expect(await saved(), isNull);
  });
}
