import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../local_llm_runtime.dart';
import 'model_speed_store.dart';

class ModelSpeedRecorder {
  final ModelSpeedStore _speeds;

  double? _lastTokensPerSecond;

  ModelSpeedRecorder(this._speeds);

  double? get lastTokensPerSecond => _lastTokensPerSecond;

  Future<void> record(
    String modelPath,
    LocalLlmReply reply,
    Duration elapsed,
  ) async {
    final tokens = reply.completionTokens;
    final time = reply.generationTime ?? elapsed;
    if (tokens == null || tokens <= 0 || time <= Duration.zero) return;

    final speed =
        tokens / (time.inMicroseconds / Duration.microsecondsPerSecond);
    _lastTokensPerSecond = speed;
    try {
      await _speeds.record(p.basename(modelPath), speed);
    } catch (e) {
      debugPrint('Could not save the speed: $e');
    }
  }
}
