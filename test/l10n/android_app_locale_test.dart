import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/android_app_locale.dart';
import 'package:freelexity/l10n/l10n.dart';
import 'package:freelexity/l10n/locale_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for MainActivity's per-app language channel.
class _AndroidSettings {
  _AndroidSettings(this.tag) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getApplicationLocale':
          return tag;
        case 'setApplicationLocale':
          writes.add(call.arguments as String?);
          tag = call.arguments as String?;
          return null;
      }
      return null;
    });
  }

  static const channel = MethodChannel(AndroidAppLocale.channelName);
  static final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  String? tag;
  final List<String?> writes = [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => _AndroidSettings.messenger
      .setMockMethodCallHandler(_AndroidSettings.channel, null));

  Future<String?> saved() async => (await SharedPreferences.getInstance())
      .getString(LocaleProvider.prefsKey);

  group('AndroidAppLocale', () {
    test('reads the language code of Android\'s per-app language', () async {
      _AndroidSettings('es-MX');
      expect(await AndroidAppLocale().read(), 'es');

      _AndroidSettings(null);
      expect(await AndroidAppLocale().read(), isNull);
    });

    test('knows nothing where there is no such setting', () async {
      expect(await AndroidAppLocale().read(), isNull);
      await AndroidAppLocale().write('fr');
    });
  });

  group('LocaleProvider and Android', () {
    test('picking a language in the app sets it in Android', () async {
      final android = _AndroidSettings(null);
      final provider = await LocaleProvider.load(syncWithAndroid: true);

      await provider.setLocale(const Locale('hi'));
      await provider.setLocale(null);

      expect(android.writes, ['hi', null]);
    });

    test('takes over a language picked in Android\'s settings', () async {
      SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
      final android = _AndroidSettings('es');

      final provider = await LocaleProvider.load(syncWithAndroid: true);

      expect(provider.locale, const Locale('es'));
      expect(await saved(), 'es');
      expect(android.writes, isEmpty);
    });

    test('hands a language picked before to Android once', () async {
      SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
      final android = _AndroidSettings(null);

      final provider = await LocaleProvider.load(syncWithAndroid: true);

      expect(provider.locale, const Locale('fr'));
      expect(android.writes, ['fr']);
    });

    test('ignores a language the app has no translation for', () async {
      SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
      _AndroidSettings('de');

      final provider = await LocaleProvider.load(syncWithAndroid: true);

      expect(provider.locale, const Locale('fr'));
    });

    test('the overlay does not touch Android\'s setting', () async {
      SharedPreferences.setMockInitialValues({LocaleProvider.prefsKey: 'fr'});
      final android = _AndroidSettings('es');

      final provider = await LocaleProvider.load();

      expect(provider.locale, const Locale('fr'));
      expect(android.writes, isEmpty);
    });
  });

  group('Android resources', () {
    const main = 'android/app/src/main';

    test('declare exactly the languages of the ARB files', () {
      final config =
          File('$main/res/xml/locales_config.xml').readAsStringSync();
      final declared = RegExp(r'<locale android:name="([\w-]+)"')
          .allMatches(config)
          .map((m) => m.group(1))
          .toSet();

      expect(
          declared,
          L10n.supportedLocales
              .map((locale) => locale.toLanguageTag())
              .toSet());
    });

    test('the manifest points Android at them', () {
      final manifest = File('$main/AndroidManifest.xml').readAsStringSync();

      expect(manifest, contains('android:localeConfig="@xml/locales_config"'));
    });

    test('MainActivity answers on the same channel', () {
      final kotlin =
          File('$main/kotlin/com/sannidhya/freelexity/MainActivity.kt')
              .readAsStringSync();

      expect(kotlin, contains('"${AndroidAppLocale.channelName}"'));
      expect(kotlin, contains('"getApplicationLocale"'));
      expect(kotlin, contains('"setApplicationLocale"'));
      expect(kotlin, contains('LocaleManager'));
    });
  });
}
