import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/search_result.dart';
import '../../utils/disk_cache.dart';
import 'timely_question.dart';

class ResultCache {
  static const String prefsKey = 'searchResultCache';

  final DiskCache _disk;

  ResultCache({DateTime Function()? clock})
    : _disk = DiskCache(
        prefsKey,
        maxEntries: 40,
        maxAge: const Duration(days: 1),
        clock: clock,
      );

  Future<List<SearchResult>?> get(String key, String query) async {
    if (!await _mayKeep(query)) return null;
    final saved = await _disk.get(key);
    if (saved == null) return null;
    try {
      return [
        for (final row in jsonDecode(saved) as List)
          SearchResult.fromMap(row as Map<String, dynamic>),
      ];
    } on Object {
      return null;
    }
  }

  Future<void> put(String key, String query, List<SearchResult> found) async {
    if (!await _mayKeep(query)) return;
    final rows = [for (final result in found) result.toMap()];
    await _disk.put(key, jsonEncode(rows));
  }

  Future<void> clear() => _disk.clear();

  Future<bool> _mayKeep(String query) async {
    if (isTimely(query)) return false;
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool('incognitoMode') ?? false);
  }
}
