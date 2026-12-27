import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/small_model_prompt.dart';

void main() {
  const content =
      '[1] A (a.org): The Antarctic Treaty was signed in 1959 by 12 countries.\n'
      '[2] B (b.org): No nation controls Antarctica. Science and peace come first there.\n'
      '[4] C (c.org): Seven states have made territorial claims in Antarctica';

  test('a fact gets a sentence and three paragraphs from the sources', () {
    final prompt = smallModelPrompt(
      question: 'who owns Antarctica',
      content: content,
    );

    expect(
      prompt.user,
      startsWith(
        '[1] The Antarctic Treaty was signed in 1959 by 12 countries.',
      ),
    );
    expect(prompt.user, endsWith('Write in English.'));
    expect(
      prompt.grammar,
      startsWith(
        r'root ::= told "\n\n" "[1] " told "\n\n" "[2] " told (" " told)? '
        r'"\n\n" "[4] " told'
        '\n',
      ),
    );
  });

  test('voice and too few sources keep the short form', () {
    for (final prompt in [
      smallModelPrompt(
        question: 'who owns Antarctica',
        content: content,
        isShort: true,
      ),
      smallModelPrompt(
        question: 'who owns Antarctica',
        content: content.split('\n').first,
      ),
    ]) {
      expect(prompt.user, contains('one to three full sentences'));
    }
  });

  test('a Hindi answer also opens with a sentence from a source', () {
    final prompt = smallModelPrompt(
      question: 'अंटार्कटिका किसका है',
      content: [
        for (final (i, what) in ['देश', 'संधि', 'बर्फ'].indexed)
          '[${i + 1}] क (a.org): $what के बारे में यह वाक्य$i लंबा$i और अलग$i बना$i है।',
      ].join('\n'),
    );

    expect(
      prompt.grammar,
      startsWith('root ::= ("[1] " | "[2] " | "[3] ") told '),
    );
  });
}
