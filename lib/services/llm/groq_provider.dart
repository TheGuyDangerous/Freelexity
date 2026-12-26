import '../groq_api_service.dart';
import 'summarization_provider.dart';

/// Summarizes through Groq's hosted API: the app's original behaviour.
class GroqProvider implements SummarizationProvider {
  GroqProvider({GroqApiService? api}) : _api = api ?? GroqApiService();

  final GroqApiService _api;

  @override
  String get id => 'groq:${GroqApiService.model}';

  @override
  String get displayName => 'Groq';

  @override
  Future<String> summarize({required String content, required String query}) =>
      _api.summarizeContent(content, query);

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) =>
      _api.chat(
        system: system,
        user: user,
        maxTokens: maxTokens,
        temperature: temperature,
      );
}
