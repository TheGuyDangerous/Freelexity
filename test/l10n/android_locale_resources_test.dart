import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/android_app_locale.dart';
import 'package:freelexity/l10n/l10n.dart';

void main() {
  const main = 'android/app/src/main';

  test('declare exactly the languages of the ARB files', () {
    final config = File('$main/res/xml/locales_config.xml').readAsStringSync();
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
    final kotlin = File('$main/kotlin/com/sannidhya/freelexity/MainActivity.kt')
        .readAsStringSync();

    expect(kotlin, contains('"${AndroidAppLocale.channelName}"'));
    expect(kotlin, contains('"getApplicationLocale"'));
    expect(kotlin, contains('"setApplicationLocale"'));
    expect(kotlin, contains('LocaleManager'));
  });
}
