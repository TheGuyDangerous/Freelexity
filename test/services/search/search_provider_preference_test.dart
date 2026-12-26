import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_result.dart';
import 'package:freelexity/services/search/search_provider_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  group('read', () {
    test('defaults to Brave on a fresh install', () async {
      expect(
        SearchProviderPreference.read(await prefsWith({})),
        SearchProviderType.brave,
      );
    });

    test('honours the legacy useGoogleSearch flag', () async {
      expect(
        SearchProviderPreference.read(
          await prefsWith({'useGoogleSearch': true}),
        ),
        SearchProviderType.google,
      );
      expect(
        SearchProviderPreference.read(
          await prefsWith({'useGoogleSearch': false}),
        ),
        SearchProviderType.brave,
      );
    });

    test('the new key wins over the legacy flag', () async {
      final prefs = await prefsWith({
        'searchProvider': 'brave',
        'useGoogleSearch': true,
      });
      expect(SearchProviderPreference.read(prefs), SearchProviderType.brave);
    });

    test('an unknown stored value falls back to the legacy flag', () async {
      final prefs = await prefsWith({
        'searchProvider': 'bing',
        'useGoogleSearch': true,
      });
      expect(SearchProviderPreference.read(prefs), SearchProviderType.google);
    });
  });

  test('write keeps the legacy flag in sync', () async {
    final prefs = await prefsWith({});

    await SearchProviderPreference.write(prefs, SearchProviderType.google);
    expect(prefs.getString('searchProvider'), 'google');
    expect(prefs.getBool('useGoogleSearch'), isTrue);

    await SearchProviderPreference.write(prefs, SearchProviderType.brave);
    expect(prefs.getString('searchProvider'), 'brave');
    expect(prefs.getBool('useGoogleSearch'), isFalse);
  });

  group('migrate', () {
    test('copies an existing Google choice to the new key', () async {
      final prefs = await prefsWith({'useGoogleSearch': true});

      expect(
        await SearchProviderPreference.migrate(prefs),
        SearchProviderType.google,
      );
      expect(prefs.getString('searchProvider'), 'google');
      expect(prefs.getBool('useGoogleSearch'), isTrue);
    });

    test('writes nothing on a fresh install', () async {
      final prefs = await prefsWith({});

      expect(
        await SearchProviderPreference.migrate(prefs),
        SearchProviderType.brave,
      );
      expect(prefs.getKeys(), isEmpty);
    });

    test('leaves an existing new value alone', () async {
      final prefs = await prefsWith({
        'searchProvider': 'google',
        'useGoogleSearch': false,
      });

      expect(
        await SearchProviderPreference.migrate(prefs),
        SearchProviderType.google,
      );
      expect(prefs.getBool('useGoogleSearch'), isFalse);
    });
  });
}
