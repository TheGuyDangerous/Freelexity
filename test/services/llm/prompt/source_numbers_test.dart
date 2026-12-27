import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/source_numbers.dart';

void main() {
  const results =
      '[1] Repo rate (a.in): The RBI raised the repo rate to 6.00% in December.\n'
      '[2] Reverse repo (b.in): The reverse repo rate stays at 5.75%.\n'
      '[4] संविधान (c.in): भारत का संविधान 26 जनवरी 1950 को लागू हुआ।';

  test('every sentence gets the result it is closest to', () {
    expect(
      withSourceNumbers(
        'The RBI raised the repo rate to 6.00%. The reverse rate is 5.75%.',
        results,
      ),
      'The RBI raised the repo rate to 6.00% [1]. '
      'The reverse rate is 5.75% [2].',
    );
  });

  test('works with Hindi and keeps the lines', () {
    expect(
      withSourceNumbers('भारत का संविधान 1950 में लागू हुआ।\n\nBye', results),
      'भारत का संविधान 1950 में लागू हुआ [4]।\n\nBye',
    );
  });

  test('a title is not the end of a sentence', () {
    expect(
      withSourceNumbers('The repo rate of Dr. Das is stable.', results),
      isNot(contains('Dr [')),
    );
  });

  test('headings, tables and code stay as they are', () {
    const answer =
        '## Repo rate raised to 6.00%.\n'
        '| **Repo rate** | raised to 6.00%. |\n'
        '```\nrepo rate raised to 6.00%.\n```';
    expect(withSourceNumbers(answer, results), answer);
  });

  test('a sentence that fits no result gets no number', () {
    const answer = 'The search results do not say who won the election.';
    expect(withSourceNumbers(answer, results), answer);
  });
}
