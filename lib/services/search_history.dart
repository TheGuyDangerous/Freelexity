import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// The answered questions the Library tab lists: JSON entries in the
/// `search_history` preference, newest first.
///
/// Searches in the app and answers of the voice assistant both end up here,
/// so the assistant's answers are not lost when the overlay closes. The
/// storage stays the preference list the Library already reads.
class SearchHistory {
  const SearchHistory({DateTime Function()? clock}) : _clock = clock;

  static const String prefsKey = 'search_history';

  final DateTime Function()? _clock;

  /// Adds [query] and its [summary] at the top, unless incognito mode is on.
  /// Returns whether the entry was added.
  ///
  /// When the newest entry already is the same question with the same
  /// answer, nothing is added: the assistant saves its answer and "Open in
  /// app" then shows the same answer in the thread screen, which saves too.
  Future<bool> add({required String query, String? summary}) async {
    final prefs = await SharedPreferences.getInstance();
    // The assistant overlay runs in its own Flutter engine, whose copy of the
    // preferences does not see what the app wrote since (and the other way
    // round), so start from what is stored.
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
