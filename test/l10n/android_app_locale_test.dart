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
  _AndroidSettings(this.tag, {this.hasSetting = true}) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'getApplicationLocale':
          return hasSetting ? tag : null;
        case 'setApplicationLocale':
          writes.add(call.arguments as String?);
          if (hasSetting) tag = call.arguments as String?;
          return hasSetting;
      }
      return null;
    });
  }

  final bool hasSetting;

  static const channel = MethodChannel(AndroidAppLocale.channelName);
  static final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  String? tag;
  final List<String?> writes = [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(
    () => _AndroidSettings.messenger.setMockMethodCallHandler(
      _AndroidSettings.channel,
      null,
    ),
  );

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
      expect(await AndroidAppLocale().write('fr'), isFalse);

      _AndroidSettings(null, hasSetting: false);
      expect(await AndroidAppLocale().write('fr'), isFalse);

      _AndroidSettings(null);
      expect(await AndroidAppLocale().write('fr'), isTrue);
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

    test(
      'follows the phone again when that is picked in Android\'s settings',
      () async {
        final android = _AndroidSettings(null);
        await (await LocaleProvider.load(syncWithAndroid: true))
            .setLocale(const Locale('es'));
        android.tag = null;

        final provider = await LocaleProvider.load(syncWithAndroid: true);

        expect(provider.locale, isNull);
        expect(await saved(), isNull);
        expect(android.writes, ['es']);
        expect(
          (await LocaleProvider.load(syncWithAndroid: true)).locale,
          isNull,
        );
      },
    );

    test('keeps the language where Android has no per-app setting', () async {
      final android = _AndroidSettings(null, hasSetting: false);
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
      final config = File('$main/res/xml/locales_config.xml')
          .readAsStringSync();
      final declared = RegExp(r'<locale android:name="([\w-]+)"')
          .allMatches(config)
          .map((m) => m.group(1))
          .toSet();

      expect(
        declared,
        L10n.supportedLocales.map((locale) => locale.toLanguageTag()).toSet(),
      );
    });

    test('the manifest points Android at them', () {
      final manifest = File('$main/AndroidManifest.xml').readAsStringSync();

      expect(manifest, contains('android:localeConfig="@xml/locales_config"'));
    });

    test('MainActivity answers on the same channel', () {
      final kotlin = File(
        '$main/kotlin/com/sannidhya/freelexity/MainActivity.kt',
      ).readAsStringSync();

      expect(kotlin, contains('"${AndroidAppLocale.channelName}"'));
      expect(kotlin, contains('"getApplicationLocale"'));
      expect(kotlin, contains('"setApplicationLocale"'));
      expect(kotlin, contains('LocaleManager'));
    });
  });
}
