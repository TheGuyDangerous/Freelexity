import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/answer_source.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/search_answer_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/assistant/answer_engine_setup.dart';
import '../../helpers/llm/counting_provider.dart';

void main() {
  setUpAnswerEngine();

  test('summarize uses page text, falling back to the snippet', () async {
    const page = 'Jaguars run up to 80 km/h.';
    const snippet = 'They swim well and hunt at night.';
    final summary = await engine.summarize('jaguar speed', const [
      AnswerSource(title: 'a', url: 'u1', snippet: 's1', content: page),
      AnswerSource(title: 'b', url: 'u2', snippet: snippet),
      AnswerSource(title: 'c', url: 'u3'),
    ]);

    expect(summary, 'A short summary.');
    expect(summarizer.query, 'jaguar speed');
    expect(summarizer.isShort, isTrue);
    expect(summarizer.content, '[1] a (): $page\n[2] b (): $snippet');
  });

  test('passes on why the summary failed', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    engine = SearchAnswerEngine(
      searchService: search,
      scraper: scraper,
      summarizer: Summarizer(
        createProvider: (_) async => throw const SummarizationException(
          'Could not reach the server at http://192.168.1.10:11434.',
        ),
      ),
    );

    await expectLater(
      engine.summarize('q', const [AnswerSource(title: 't', url: 'u')]),
      throwsA(
        isA<AnswerEngineException>().having(
          (e) => e.message,
          'message',
          contains('Could not reach the server'),
        ),
      ),
    );
  });

  test(
    'summarizes with the provider chosen in settings, through the cache',
    () async {
      SharedPreferences.setMockInitialValues({
        'searchProvider': 'google',
        LlmSettingsStore.providerKey: 'localServer',
        LlmSettingsStore.serverEndpointKey: 'http://192.168.1.10:11434',
        LlmSettingsStore.serverModelKey: 'llama3.2',
      });
      final provider = CountingProvider('server:test');
      final seen = <LlmSettings>[];
      engine = SearchAnswerEngine(
        searchService: search,
        scraper: scraper,
        summarizer: Summarizer(
          createProvider: (settings) async {
            seen.add(settings);
            return provider;
          },
        ),
      );
      const sources = [AnswerSource(title: 'a', url: 'u1', content: 'page')];

      final first = await engine.summarize('jaguar speed', sources);
      final second = await engine.summarize('jaguar speed', sources);

      expect(first, 'server:test summary #1 of "jaguar speed"');
      expect(second, first);
      expect(seen.first.provider, SummarizationProviderType.localServer);
      expect(provider.calls, 1, reason: 'the repeat comes from the cache');
    },
  );
}
