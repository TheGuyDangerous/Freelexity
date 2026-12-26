import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/claude/claude_provider.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search/search_answer_builder.dart';
import 'package:freelexity/utils/answer_timing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/llm/fake_claude.dart';
import '../../../helpers/search/fake_scraper.dart';

void main() {
  late FakeClaude claude;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    saveClaudeKey();
    claude = FakeClaude();
  });

  Future<Map<String, dynamic>> search(
    List<Map<String, dynamic>> drafts, {
    String model = 'claude-opus-5-5',
  }) =>
      SearchAnswerBuilder(
        scraper: FakeScraper(otherPage: (_) => 'A page'),
        summarizer: Summarizer(
          createProvider: (_) async =>
              ClaudeProvider(model: model, api: claude.api),
        ),
      ).build(
        'capital',
        [
          {'url': 'https://a.example'},
        ],
        timing: AnswerTiming(),
        onDraft: drafts.add,
      );

  test('hands the growing answer and its writer to the screen', () async {
    claude.events = claudeEvents(['Par', 'is.']);
    final drafts = <Map<String, dynamic>>[];

    final answer = await search(drafts);

    expect(drafts.map((draft) => draft['summary']), ['', 'Par', 'Paris.']);
    expect(drafts.first['searchResults'], hasLength(1));
    expect(drafts.last['model'], 'Opus 5.5');
    expect(answer['summary'], 'Paris.');
    expect(answer['model'], 'Opus 5.5');
  });

  test('each model has its own cached answer', () async {
    await search([]);
    await search([]);
    expect(claude.requests, hasLength(1));

    await search([], model: 'claude-haiku-5-5');
    expect(claude.requests, hasLength(2));
  });

  test('an answer from another model is named and not kept', () async {
    claude.events = claudeEvents(['Paris.'], model: 'claude-opus-4-8');

    expect((await search([]))['model'], 'Opus 4.8');
    await search([]);
    expect(claude.requests, hasLength(2));
  });
}
