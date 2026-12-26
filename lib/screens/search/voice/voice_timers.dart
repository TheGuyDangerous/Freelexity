import 'dart:async';

import 'package:flutter/foundation.dart';

class VoiceTimers {
  static const Duration _silenceTimeout = Duration(seconds: 3);
  static const Duration _noSpeechTimeout = Duration(seconds: 5);
  static const Duration _maxDuration = Duration(minutes: 1);

  final VoidCallback onTimeUp;

  bool _heardSpeech = false;
  Timer? _quietTimer;
  Timer? _maxTimer;

  VoiceTimers({required this.onTimeUp});

  bool get heardSpeech => _heardSpeech;

  void start() {
    _maxTimer = Timer(_maxDuration, onTimeUp);
    _waitForQuiet();
  }

  void hearSpeech() {
    _heardSpeech = true;
    if (_maxTimer?.isActive ?? false) _waitForQuiet();
  }

  void _waitForQuiet() {
    _quietTimer?.cancel();
    _quietTimer = Timer(
      _heardSpeech ? _silenceTimeout : _noSpeechTimeout,
      onTimeUp,
    );
  }

  void stop() {
    _quietTimer?.cancel();
    _maxTimer?.cancel();
  }
}
