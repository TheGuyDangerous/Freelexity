import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';

class CountingSummarizer {
  final Map<SummarizationProviderType, CountingProvider> providers = {
    SummarizationProviderType.groq: CountingProvider('groq:test'),
    SummarizationProviderType.localServer: CountingProvider('server:test'),
    SummarizationProviderType.onDevice: CountingProvider('device:test'),
  };
  final List<LlmSettings> seen = [];

  Future<String> summarize({required String content, required String query}) =>
      Summarizer(
        createProvider: (settings) async {
          seen.add(settings);
          return providers[settings.provider]!;
        },
      ).summarize(content: content, query: query);
}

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
  }) => throw UnimplementedError();
}
