import 'package:flutter/foundation.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

class CountingProvider implements SummarizationProvider {
  @override
  final String id;
  final bool fail;
  int calls = 0;

  CountingProvider(this.id, {this.fail = false});

  @override
  String get displayName => id;

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  }) async {
    calls++;
    if (fail) throw const SummarizationException('model offline');
    return '$id summary #$calls of "$query"';
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  }) => throw UnimplementedError();
}
