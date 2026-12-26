import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class DiskCache {
  final String name;
  final int maxEntries;
  final Duration maxAge;
  final DateTime Function() _clock;

  DiskCache(
    this.name, {
    required this.maxEntries,
    required this.maxAge,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  Future<String?> get(String key) async {
    final entry = (await _read())[key];
    return entry == null || _isExpired(entry) ? null : entry.text;
  }

  Future<void> put(String key, String text) async {
    final entries = await _read()
      ..removeWhere((_, entry) => _isExpired(entry))
      ..remove(key);
    entries[key] = (text: text, savedAt: _clock());

    final sorted = entries.entries.toList()
      ..sort((a, b) => b.value.savedAt.compareTo(a.value.savedAt));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      name,
      jsonEncode({
        for (final MapEntry(:key, :value) in sorted.take(maxEntries))
          key: {'s': value.text, 't': value.savedAt.millisecondsSinceEpoch},
      }),
    );
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(name);
  }

  bool _isExpired(_Entry entry) => _clock().difference(entry.savedAt) > maxAge;

  Future<Map<String, _Entry>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = <String, _Entry>{};
    try {
      final data = jsonDecode(prefs.getString(name) ?? '{}');
      (data as Map<String, dynamic>).forEach((key, value) {
        if (value is Map && value['s'] is String && value['t'] is int) {
          entries[key] = (
            text: value['s'] as String,
            savedAt: DateTime.fromMillisecondsSinceEpoch(value['t'] as int),
          );
        }
      });
    } on Object {
      return {};
    }
    return entries;
  }
}

typedef _Entry = ({String text, DateTime savedAt});
