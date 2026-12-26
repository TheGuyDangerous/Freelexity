import 'package:shared_preferences/shared_preferences.dart';

import '../models/search_result.dart';

/// Where the chosen search provider is stored.
///
/// Versions up to 0.28 stored a `useGoogleSearch` bool. It is still read
/// when the `searchProvider` key is missing, migrated to that key on first
/// use, and kept in sync on every write so the choice survives a downgrade.
class SearchProviderPreference {
  const SearchProviderPreference._();

  static const key = 'searchProvider';
  static const legacyKey = 'useGoogleSearch';

  /// The saved provider; Brave when nothing was ever saved.
  static SearchProviderType read(SharedPreferences prefs) {
    final stored = SearchProviderType.tryParse(prefs.getString(key));
    if (stored != null) return stored;
    return prefs.getBool(legacyKey) ?? false
        ? SearchProviderType.google
        : SearchProviderType.brave;
  }

  static Future<void> write(
    SharedPreferences prefs,
    SearchProviderType provider,
  ) async {
    await prefs.setString(key, provider.name);
    await prefs.setBool(legacyKey, provider == SearchProviderType.google);
  }

  /// Like [read], but also copies a legacy `useGoogleSearch` value to the
  /// new key the first time it is seen.
  static Future<SearchProviderType> migrate(SharedPreferences prefs) async {
    final provider = read(prefs);
    final hasNewValue =
        SearchProviderType.tryParse(prefs.getString(key)) != null;
    if (!hasNewValue && prefs.containsKey(legacyKey)) {
      await write(prefs, provider);
    }
    return provider;
  }
}
