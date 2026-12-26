import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/answer_source.dart';
import '../../models/voice_answer.dart';

class AssistantHandoff {
  const AssistantHandoff({
    this.maxAge = const Duration(minutes: 10),
    this._clock,
  });

  static const String prefsKey = 'assistantHandoff';

  final Duration maxAge;
  final DateTime Function()? _clock;

  DateTime _now() => (_clock ?? DateTime.now)();

  Future<void> save(VoiceAnswer answer) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      prefsKey,
      jsonEncode({
        'query': answer.query,
        'summary': answer.summary,
        'spokenText': answer.spokenText,
        'sources': [
          for (final source in answer.sources) source.toSearchResult(),
        ],
        'savedAt': _now().millisecondsSinceEpoch,
      }),
    );
  }

  Future<VoiceAnswer?> take() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final raw = prefs.getString(prefsKey);
    if (raw == null) return null;
    await prefs.remove(prefsKey);
    try {
      final data = jsonDecode(raw);
      if (data case {
        'query': final String query,
        'summary': final String summary,
        'savedAt': final int savedAt,
      }) {
        final age = _now()
            .difference(DateTime.fromMillisecondsSinceEpoch(savedAt))
            .abs();
        if (age > maxAge) return null;
        final sources = data['sources'];
        return VoiceAnswer(
          query: query,
          summary: summary,
          spokenText: data['spokenText'] is String
              ? data['spokenText'] as String
              : summary,
          sources: [
            if (sources is List)
              for (final source in sources)
                if (source is Map<String, dynamic>)
                  AnswerSource.fromSearchResult(source),
          ],
        );
      }
    } on FormatException catch (e) {
      debugPrint('Could not read the assistant answer: $e');
    }
    return null;
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefsKey);
  }
}
