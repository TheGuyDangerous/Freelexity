import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers recent summaries so the same query over the same page text
/// does not run the model again. That matters most for on-device models,
/// which take tens of seconds per summary.
///
/// Entries are keyed by provider, query and content, so a changed page or
/// a different model never gets a stale answer. Only the newest
/// [maxEntries] are kept, each for at most [maxAge].
class SummaryCache {
  SummaryCache({
    this.maxEntries = 50,
    this.maxAge = const Duration(days: 7),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String prefsKey = 'summaryCache';

  final int maxEntries;
  final Duration maxAge;
  final DateTime Function() _clock;

  static String keyFor({
    required String providerId,
    required String query,
    required String content,
  }) {
    final input = utf8.encode('$providerId\u0000$query\u0000$content');
    return sha256.convert(input).toString();
  }

  Future<String?> get(String key) async {
    final entries = await _read();
    final entry = entries[key];
    if (entry == null) return null;
    if (_isExpired(entry)) {
      entries.remove(key);
      await _write(entries);
      return null;
    }
    return entry.summary;
  }

  Future<void> put(String key, String summary) async {
    final entries = await _read()
      ..removeWhere((_, entry) => _isExpired(entry))
      ..remove(key);
    entries[key] = _Entry(summary, _clock());

    final sorted = entries.entries.toList()
      ..sort((a, b) => b.value.savedAt.compareTo(a.value.savedAt));
    await _write(Map.fromEntries(sorted.take(maxEntries)));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefsKey);
  }

  bool _isExpired(_Entry entry) => _clock().difference(entry.savedAt) > maxAge;

  Future<Map<String, _Entry>> _read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsKey);
    if (raw == null) return {};
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final entries = <String, _Entry>{};
      data.forEach((key, value) {
        if (value is Map && value['s'] is String && value['t'] is int) {
          entries[key] = _Entry(
            value['s'] as String,
            DateTime.fromMillisecondsSinceEpoch(value['t'] as int),
          );
        }
      });
      return entries;
    } on Object {
      // A damaged cache is only a cache: start over.
      return {};
    }
  }

  Future<void> _write(Map<String, _Entry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      prefsKey,
      jsonEncode({
        for (final e in entries.entries)
          e.key: {
            's': e.value.summary,
            't': e.value.savedAt.millisecondsSinceEpoch,
          },
      }),
    );
  }
}

class _Entry {
  const _Entry(this.summary, this.savedAt);

  final String summary;
  final DateTime savedAt;
}
