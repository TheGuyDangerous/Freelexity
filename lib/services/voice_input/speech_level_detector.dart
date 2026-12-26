import 'dart:math';

class SpeechLevelDetector {
  static const double _noReading = -100;

  static const double _quietestSpeech = -42;

  static const double _aboveNoise = 10;

  static const double _noiseRise = 0.3;

  double? _noise;

  bool isSpeech(double dbfs) {
    if (!dbfs.isFinite || dbfs <= _noReading) return false;
    final before = _noise;
    final noise = _noise = before == null
        ? dbfs
        : min(dbfs, before + _noiseRise);
    return dbfs >= max(_quietestSpeech, noise + _aboveNoise);
  }
}
