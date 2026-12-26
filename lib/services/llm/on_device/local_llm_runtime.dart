import 'package:flutter/foundation.dart';

abstract interface class LocalLlmRuntime {
  Future<void> load(String modelPath, {required int contextSize});

  Future<LocalLlmReply> generate({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
    ValueChanged<String>? onText,
  });

  void stop();

  Future<void> unload();
}

class LocalLlmReply {
  const LocalLlmReply(this.text, {this.completionTokens, this.generationTime});

  final String text;

  final int? completionTokens;

  final Duration? generationTime;
}
