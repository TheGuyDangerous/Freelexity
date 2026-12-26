import 'package:flutter/foundation.dart';

abstract final class AnswerTiming {
  static final Stopwatch _watch = Stopwatch();
  static final Set<String> _seen = {};

  static void start() {
    _seen.clear();
    _watch
      ..reset()
      ..start();
  }

  static void mark(String step) {
    if (!kDebugMode || !_seen.add(step)) return;
    debugPrint('Timing: $step after ${_watch.elapsedMilliseconds} ms');
  }
}
