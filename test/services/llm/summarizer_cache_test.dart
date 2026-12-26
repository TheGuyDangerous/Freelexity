import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/llm_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/llm/counting_summarizer.dart';
import '../../helpers/l10n/l10n.dart';

void main() {
  late CountingSummarizer summarizer;

  setUp(() => summarizer = CountingSummarizer());

  test('serves a repeated summary from the cache', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });

    final first = await summarizer.summarize(content: 'page', query: 'q');
    final second = await summarizer.summarize(content: 'page', query: 'q');
    final changedPage = await summarizer.summarize(
      content: 'new page',
      query: 'q',
    );

    final server = summarizer.providers[SummarizationProviderType.localServer]!;
    expect(second, first);
    expect(changedPage, isNot(first));
    expect(server.calls, 2);
  });

  test('a summary in another language is written again', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
    });
    await summarizer.summarize(content: 'page', query: 'q');

    useLocale('es');
    await summarizer.summarize(content: 'page', query: 'q');
    await summarizer.summarize(content: 'page', query: 'q');

    expect(
      summarizer.providers[SummarizationProviderType.localServer]!.calls,
      2,
      reason: 'one in English, one in Spanish, then from the cache',
    );
  });

  test('incognito mode neither reads nor writes the cache', () async {
    SharedPreferences.setMockInitialValues({
      LlmSettingsStore.providerKey: 'localServer',
      'incognitoMode': true,
    });

    await summarizer.summarize(content: 'page', query: 'q');
    await summarizer.summarize(content: 'page', query: 'q');

    expect(
      summarizer.providers[SummarizationProviderType.localServer]!.calls,
      2,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('summaryCache'), isNull);
  });
}
