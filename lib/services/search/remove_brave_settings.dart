import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_result.dart';

Future<void> removeBraveSettings() async {
  final prefs = await SharedPreferences.getInstance();
  final hadChoice =
      prefs.containsKey('searchProvider') ||
      prefs.containsKey('useGoogleSearch');
  await prefs.remove('braveApiKey');
  await prefs.remove('useGoogleSearch');
  if (hadChoice) {
    await prefs.setString('searchProvider', SearchProviderType.google.name);
  }
}
