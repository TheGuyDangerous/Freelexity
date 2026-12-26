import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/l10n/android_app_locale.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/platform/android_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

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
}
