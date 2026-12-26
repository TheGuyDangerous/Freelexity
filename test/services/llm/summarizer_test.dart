import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/counting_provider.dart';
import '../../helpers/llm/counting_summarizer.dart';

void main() {
  late CountingSummarizer summarizer;

  setUp(() => summarizer = CountingSummarizer());

  test('uses the provider chosen in settings, with no Groq key', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'onDevice',
      LlmSettingsStore.onDeviceModelKey: 'model.gguf',
    });

    final summary = await summarizer.summarize(
      content: 'page',
      query: 'offline?',
    );

    expect(summary, 'device:test summary #1 of "offline?"');
    expect(summarizer.seen.single.onDeviceModelFile, 'model.gguf');
    expect(summarizer.providers[SummarizationProviderType.groq]!.calls, 0);
  });

  test('switching provider does not reuse another model\'s summary', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'groq',
    });
    await summarizer.summarize(content: 'page', query: 'q');

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LlmSettingsStore.providerKey, 'onDevice');
    final summary = await summarizer.summarize(content: 'page', query: 'q');

    expect(summary, startsWith('device:test'));
  });

  test('failures reach the caller and are not cached', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    summarizer.providers[SummarizationProviderType.localServer] =
        CountingProvider('server:test', fail: true);

    for (var i = 0; i < 2; i++) {
      await expectLater(
        summarizer.summarize(content: 'page', query: 'q'),
        throwsA(isA<SummarizationException>()),
      );
    }
    expect(
      summarizer.providers[SummarizationProviderType.localServer]!.calls,
      2,
    );
  });
}
