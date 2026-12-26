import 'package:flutter/foundation.dart';

import '../summarization_provider.dart';
import 'groq_api_service.dart';

class GroqProvider implements SummarizationProvider {
  GroqProvider({GroqApiService? api}) : _api = api ?? GroqApiService();

  final GroqApiService _api;

  @override
  String get id => 'groq:${GroqApiService.model}';

  @override
  String get displayName => GroqApiService.modelName;

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  }) => _api.summarizeContent(content, query);

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  }) => _api.chat(
    system: system,
    user: user,
    maxTokens: maxTokens,
    temperature: temperature,
  );
}
