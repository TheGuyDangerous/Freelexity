import 'package:flutter/foundation.dart';

class AnswerTiming {
  final Stopwatch _watch = Stopwatch()..start();
  final Set<String> _seen = {};

  void mark(String step) {
    if (!kDebugMode || !_seen.add(step)) return;
    debugPrint('Timing: $step after ${_watch.elapsedMilliseconds} ms');
  }
}
