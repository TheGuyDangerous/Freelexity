class SilenceDetector {
  SilenceDetector({
    this.speechThreshold = 0.35,
    this.silenceAfterSpeech = const Duration(milliseconds: 1500),
    this.noSpeechTimeout = const Duration(seconds: 8),
    this.maxDuration = const Duration(seconds: 30),
  });

  final double speechThreshold;

  final Duration silenceAfterSpeech;

  final Duration noSpeechTimeout;

  final Duration maxDuration;

  bool _heardSpeech = false;
  Duration _lastSpeechAt = Duration.zero;

  bool get heardSpeech => _heardSpeech;

  bool add(double level, Duration elapsed) {
    if (elapsed >= maxDuration) return true;
    if (level >= speechThreshold) {
      _heardSpeech = true;
      _lastSpeechAt = elapsed;
      return false;
    }
    if (_heardSpeech) return elapsed - _lastSpeechAt >= silenceAfterSpeech;
    return elapsed >= noSpeechTimeout;
  }

  static double normalizeDbfs(double dbfs) {
    if (dbfs.isNaN) return 0;
    return ((dbfs + 50) / 45).clamp(0.0, 1.0);
  }
}
