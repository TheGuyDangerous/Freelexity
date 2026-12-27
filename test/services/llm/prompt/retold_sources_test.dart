import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/retold_sources.dart';

void main() {
  List<String> numbersFor(String question, List<String> texts) => [
    for (final source in retoldSources(question, texts.join('\n')))
      source.number,
  ];

  const treaty =
      '[1] Treaty (a.org): The Antarctic Treaty was signed in 1959 by 12 '
      'countries. It keeps the';
  const penguins =
      '[4] Life (d.org): Penguins and seals live on the coast of Antarctica.';

  test('skips other topics, very short texts and what was already said', () {
    expect(
      numbersFor('who owns Antarctica', [
        treaty,
        '[2] Food (b.org): The best street food is sold in Varanasi at night.',
        '[3] Copy (c.org): The Antarctic Treaty was signed in 1959, by 12.',
        '[5] Map (e.org): Antarctica from above.',
        penguins,
      ]),
      ['1', '4'],
    );
  });

  test('ends a text at its last whole sentence and counts them', () {
    final source = retoldSources('who owns Antarctica', treaty).single;

    expect(
      source.text,
      'The Antarctic Treaty was signed in 1959 by 12 countries.',
    );
    expect(source.sentences, 1);
  });

  test('Hindi answers are only made from Hindi texts', () {
    const hindi =
        '[2] संधि (b.org): अंटार्कटिका किसी एक देश का नहीं है और वहाँ संधि लागू है।';
    expect(numbersFor('अंटार्कटिका किसका है', [treaty, hindi]), ['2']);
  });

  test('long pages share the room', () {
    final page = 'Antarctica is cold and wide. ' * 200;
    final sources = retoldSources(
      'who owns Antarctica',
      '[1] a (a.org): $page\n$penguins',
    );
    expect(sources.first.text.length, inInclusiveRange(3000, 4000));
  });
}
