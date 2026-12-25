/// Decides when someone has finished talking from a stream of input levels,
/// for recorders (Whisper) that have no end-of-speech detection of their own.
class SilenceDetector {
  SilenceDetector({
    this.speechThreshold = 0.35,
    this.silenceAfterSpeech = const Duration(milliseconds: 1500),
    this.noSpeechTimeout = const Duration(seconds: 8),
    this.maxDuration = const Duration(seconds: 30),
  });

  /// Levels (0..1) at or above this count as speech.
  final double speechThreshold;

  /// Quiet time after speech that ends the question.
  final Duration silenceAfterSpeech;

  /// Give up when nothing is said for this long.
  final Duration noSpeechTimeout;

  /// Hard limit for one question.
  final Duration maxDuration;

  bool _heardSpeech = false;
  Duration _lastSpeechAt = Duration.zero;

  bool get heardSpeech => _heardSpeech;

  /// Feeds the level measured [elapsed] after recording started. Returns true
  /// once the recording should stop.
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

  /// Maps a dBFS amplitude (-160 silent .. 0 loudest, as `record` reports
  /// it) to 0..1. Normal speech near the phone lands around 0.4-0.8.
  static double normalizeDbfs(double dbfs) {
    if (dbfs.isNaN) return 0;
    return ((dbfs + 50) / 45).clamp(0.0, 1.0).toDouble();
  }
}
