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
        maxEntries: 120,
        maxAge: const Duration(days: 1),
        clock: clock,
      );

  Future<List<SearchResult>?> get(String key, String query) =>
      _read(key, query, (row) => SearchResult.fromMap(row));

  Future<void> put(String key, String query, List<SearchResult> found) =>
      _write(key, query, [for (final result in found) result.toMap()]);

  Future<List<ImageResult>?> images(String key, String query) =>
      _read('images|$key', query, (row) => ImageResult.fromMap(row));

  Future<void> putImages(String key, String query, List<ImageResult> found) =>
      _write('images|$key', query, [for (final image in found) image.toMap()]);

  Future<List<String>?> questions(String key, String query) =>
      _read('questions|$key', query, (row) => row['text'] as String);

  Future<void> putQuestions(String key, String query, List<String> found) =>
      _write('questions|$key', query, [
        for (final question in found) {'text': question},
      ]);

  Future<void> clear() => _disk.clear();

  Future<List<T>?> _read<T>(
    String key,
    String query,
    T Function(Map<String, dynamic> row) read,
  ) async {
    if (!await _mayKeep(query)) return null;
    final saved = await _disk.get(key);
    if (saved == null) return null;
    try {
      final rows = jsonDecode(saved) as List;
      return [for (final row in rows) read(row as Map<String, dynamic>)];
    } on Object {
      return null;
    }
  }

  Future<void> _write(
    String key,
    String query,
    List<Map<String, dynamic>> rows,
  ) async {
    if (rows.isEmpty || !await _mayKeep(query)) return;
    await _disk.put(key, jsonEncode(rows));
  }

  Future<bool> _mayKeep(String query) async {
    if (isTimely(query)) return false;
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool('incognitoMode') ?? false);
  }
}
