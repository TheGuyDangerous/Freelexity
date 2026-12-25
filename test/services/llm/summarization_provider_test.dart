import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

void main() {
  group('SummarizationPrompt.user', () {
    test('puts the query before the content', () {
      expect(
        SummarizationPrompt.user(query: 'q', content: 'page text'),
        'Query: q\nContent: page text',
      );
    });

    test('cuts content to the given length', () {
      expect(
        SummarizationPrompt.user(
            query: 'q', content: 'abcdefghij', maxContentChars: 4),
        'Query: q\nContent: abcd',
      );
    });
  });

  group('SummarizationPrompt.cleanReply', () {
    test('removes reasoning blocks and surrounding space', () {
      expect(
        SummarizationPrompt.cleanReply(
            '<think>step 1\nstep 2</think>\n  Final answer. '),
        'Final answer.',
      );
    });

    test('leaves ordinary replies alone', () {
      expect(
          SummarizationPrompt.cleanReply('Plain summary.'), 'Plain summary.');
    });
  });

  test('SummarizationException shows its message', () {
    expect(const SummarizationException('Readable').toString(), 'Readable');
  });
}
