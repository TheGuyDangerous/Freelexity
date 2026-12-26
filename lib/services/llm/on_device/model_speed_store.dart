import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Remembers how fast each on-device model last wrote on this phone, in
/// tokens per second, for the model manager.
class ModelSpeedStore {
  const ModelSpeedStore();

  static const String prefsKey = 'onDeviceModelSpeeds';

  /// The last speeds, by model file name.
  Future<Map<String, double>> all() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(prefsKey);
    if (raw == null) return {};
    try {
      final data = jsonDecode(raw);
      if (data is! Map) return {};
      return {
        for (final MapEntry(:key, :value) in data.entries)
          if (key is String && value is num) key: value.toDouble(),
      };
    } on FormatException {
      return {};
    }
  }

  Future<void> record(String fileName, double tokensPerSecond) async {
    final speeds = await all();
    speeds[fileName] = tokensPerSecond;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, jsonEncode(speeds));
  }

  /// Forgets [fileName], for example when the model is deleted.
  Future<void> remove(String fileName) async {
    final speeds = await all();
    if (speeds.remove(fileName) == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefsKey, jsonEncode(speeds));
  }
}
