import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarizer.dart';

import 'counting_provider.dart';

class CountingSummarizer {
  final Map<SummarizationProviderType, CountingProvider> providers = {
    SummarizationProviderType.claude: CountingProvider('claude:test'),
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
