import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/voice_assistant_models.dart';

/// Carries an answer from the assistant overlay to the app.
///
/// "Open in app" on the overlay [save]s the answer and opens the app, whose
/// home screen [take]s it and shows the full thread. The overlay and the app
/// run in two Flutter engines of the same process; the preferences are what
/// both can read.
class AssistantHandoff {
  const AssistantHandoff({
    this.maxAge = const Duration(minutes: 10),
    DateTime Function()? clock,
  }) : _clock = clock;

  static const String prefsKey = 'assistantHandoff';

  /// An answer older than this is not shown any more: the app was not
  /// opened for it after all (for example onboarding came first).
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

  /// The answer waiting to be shown, which is no longer waiting afterwards,
  /// or null when there is none.
  Future<VoiceAnswer?> take() async {
    final prefs = await SharedPreferences.getInstance();
    // Written by the overlay's engine, so not in this engine's cached copy.
    await prefs.reload();
    final raw = prefs.getString(prefsKey);
    if (raw == null) return null;
    await prefs.remove(prefsKey);
    try {
      final data = jsonDecode(raw);
      if (data
          case {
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

  /// Drops a waiting answer, when the app could not be opened for it.
  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefsKey);
  }
}
