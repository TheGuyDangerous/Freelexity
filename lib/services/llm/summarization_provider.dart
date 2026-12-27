import 'package:flutter/foundation.dart';

abstract interface class SummarizationProvider {
  String get id;

  String get displayName;

  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  });

  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  });
}

class SummarizationException implements Exception {
  const SummarizationException(this.message);

  final String message;

  @override
  String toString() => message;
}
