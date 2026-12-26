import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_result.dart';

class SearchProviderPreference {
  const SearchProviderPreference._();

  static const key = 'searchProvider';
  static const legacyKey = 'useGoogleSearch';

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
