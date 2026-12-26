import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SearchHistory {
  const SearchHistory({this._clock});

  static const String prefsKey = 'search_history';

  final DateTime Function()? _clock;

  Future<bool> add({required String query, String? summary}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    if (prefs.getBool('incognitoMode') ?? false) return false;

    final history = prefs.getStringList(prefsKey) ?? [];
    if (history.isNotEmpty && _isSame(history.first, query, summary)) {
      return false;
    }
    history.insert(
      0,
      jsonEncode({
        'query': query,
        'summary': summary,
        'timestamp': (_clock ?? DateTime.now)().toIso8601String(),
      }),
    );
    await prefs.setStringList(prefsKey, history);
    return true;
  }

  static bool _isSame(String entry, String query, String? summary) {
    try {
      final data = jsonDecode(entry);
      return data is Map &&
          data['query'] == query &&
          data['summary'] == summary;
    } on FormatException {
      return false;
    }
  }
}
