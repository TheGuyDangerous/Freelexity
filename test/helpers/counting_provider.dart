import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

class CountingProvider implements SummarizationProvider {
  int calls = 0;

  @override
  String get id => 'server:http://192.168.1.10:11434:llama3.2';

  @override
  String get displayName => 'Local server';

  @override
  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    calls++;
    return 'Local summary of "$query".';
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) => throw UnimplementedError();
}
