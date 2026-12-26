import 'dart:math';

/// Tells talking from background noise by the recorder's input level, for
/// Whisper, which has no live results to go by.
///
/// The background noise is measured while recording: it is the quietest level
/// heard, and it creeps up slowly so one dropout does not count for good.
class SpeechLevelDetector {
  /// Readings below this are not real: the recorder has no audio yet.
  static const double _noReading = -100;

  /// Quieter than this (in dBFS) is never speech, also in a silent room.
  static const double _quietestSpeech = -42;

  /// How much louder than the background speech is, in dB.
  static const double _aboveNoise = 10;

  /// How fast the background level may rise, in dB per reading.
  static const double _noiseRise = 0.3;

  double? _noise;

  /// Whether [dbfs], a level from -160 (silent) to 0 (loudest), is speech.
  bool isSpeech(double dbfs) {
    if (!dbfs.isFinite || dbfs <= _noReading) return false;
    final before = _noise;
    final noise = _noise = before == null
        ? dbfs
        : min(dbfs, before + _noiseRise);
    return dbfs >= max(_quietestSpeech, noise + _aboveNoise);
  }
}
