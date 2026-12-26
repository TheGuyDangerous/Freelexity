import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_provider.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

import '../../../helpers/llm/fake_claude.dart';

void main() {
  late FakeClaude claude;

  setUp(() {
    claude = FakeClaude();
    saveClaudeKey();
  });

  Future<String> ask({String model = 'claude-opus-5-5'}) => ClaudeProvider(
    model: model,
    api: claude.api,
  ).summarize(content: 'Page text', query: 'capital of France');

  test('sends only what the newest models accept', () async {
    await ask();

    final request = claude.requests.single;
    expect('${request.url}', 'https://api.anthropic.com/v1/messages');
    expect(request.headers['x-api-key'], testClaudeKey);
    expect(request.headers['anthropic-version'], '2026-10-21');
    expect(
      request.headers['anthropic-beta'],
      'server-side-fallback-2026-07-01',
    );
    expect(claude.sent, {
      'model': 'claude-opus-5-5',
      'max_tokens': 8000,
      'stream': true,
      'output_config': {'effort': 'low'},
      'fallbacks': 'default',
      'system': SummarizationPrompt.system,
      'messages': [
        {
          'role': 'user',
          'content': 'Query: capital of France\nContent: Page text',
        },
      ],
    });
  });

  test('Haiku is asked without a fallback, which it does not have', () async {
    await ask(model: 'claude-haiku-5-5');

    expect(claude.sent.containsKey('fallbacks'), isFalse);
    expect(
      claude.requests.single.headers.containsKey('anthropic-beta'),
      isFalse,
    );
  });

  test('hands over the answer while it is being written', () async {
    claude.events = claudeEvents(['Par', 'is', '. ']);
    final seen = <String>[];

    final answer = await ClaudeProvider(
      model: 'claude-opus-5-5',
      api: claude.api,
    ).summarize(content: '', query: 'q', onText: seen.add);

    expect(seen, ['Par', 'Paris', 'Paris. ']);
    expect(answer, 'Paris.');
  });

  test('says so when the answer hit the length limit', () async {
    claude.events = claudeEvents(['Paris is'], stopReason: 'max_tokens');

    expect(
      await ask(),
      'Paris is\n\n(The answer got too long and was cut off here.)',
    );
  });

  test('names the model that took over', () async {
    claude.events = [
      ...claudeEvents(['Paris '], stopReason: null),
      {
        'type': 'content_block_start',
        'content_block': {
          'type': 'fallback',
          'to': {'model': 'claude-opus-4-8'},
        },
      },
      ...claudeEvents(['it is.']).skip(2),
    ];
    final provider = ClaudeProvider(model: 'claude-fable-5-2', api: claude.api);

    expect(provider.displayName, 'Fable 5.2');
    expect(await provider.summarize(content: '', query: 'q'), 'Paris it is.');
    expect(provider.displayName, 'Opus 4.8');
  });
}
