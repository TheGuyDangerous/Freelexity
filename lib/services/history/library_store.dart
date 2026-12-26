import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LibraryStore {
  static const int maxItems = 50;

  Future<bool> isIncognito() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs.getBool('incognitoMode') ?? false;
  }

  Future<List<Map<String, dynamic>>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('saved_threads') ?? [];
    final history = prefs.getStringList('search_history') ?? [];
    final items = <Map<String, dynamic>>[];

    for (final item in [..._read(saved, true), ..._read(history, false)]) {
      if (!items.any((other) => isSameItem(other, item))) items.add(item);
    }
    return items..sort((a, b) => _time(b).compareTo(_time(a)));
  }

  Future<void> save(List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = items.where((item) => item['isSaved'] == true);
    final history = items.where((item) => item['isSaved'] != true);

    await prefs.setStringList('saved_threads', saved.map(jsonEncode).toList());
    await prefs.setStringList(
      'search_history',
      history.map(jsonEncode).toList(),
    );
  }

  static bool isSameItem(Map<String, dynamic> a, Map<String, dynamic> b) {
    return a['query'] == b['query'] && a['timestamp'] == b['timestamp'];
  }

  DateTime _time(Map<String, dynamic> item) =>
      DateTime.parse(item['timestamp'] as String);

  List<Map<String, dynamic>> _read(List<String> entries, bool isSaved) {
    final items = <Map<String, dynamic>>[];
    for (final entry in entries) {
      try {
        final item = jsonDecode(entry) as Map<String, dynamic>;
        items.add({...item, 'isSaved': isSaved});
      } catch (_) {
        continue;
      }
    }
    return items;
  }
}
