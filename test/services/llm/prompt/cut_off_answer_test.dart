import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/cut_off_answer.dart';

void main() {
  for (final (what, text, expected) in [
    ('half a sentence', 'Bees dance. They al', 'Bees dance. …'),
    ('the source stays', 'Honey keeps. [2] It h', 'Honey keeps. [2] …'),
    ('Hindi', 'शहद मीठा है। मधुमक्खि', 'शहद मीठा है। …'),
    ('half a point', '- **Wax:** seals it.\n- **Fan', '- **Wax:** seals it. …'),
    ('a number of a list', 'Do this:\n1. Wash.\n2. Dr', 'Do this:\n1. Wash. …'),
    ('a lonely heading', 'It is wax.\n\n## Why\n\nBec', 'It is wax. …'),
    ('open code', 'Run:\n```\na()\nb(', 'Run:\n```\na()\n```\n …'),
    ('no sentence at all', 'Bees and', 'Bees and …'),
  ]) {
    test('ends a cut-off answer cleanly: $what', () {
      expect(endAtLastSentence(text), expected);
      expect(isCutOff(expected), isTrue);
    });
  }

  test('a finished answer is not cut off', () {
    expect(isCutOff('Bees dance.'), isFalse);
    expect(withoutCutOffMark('Bees dance.'), 'Bees dance.');
    expect(withoutCutOffMark('Bees dance. …'), 'Bees dance.');
  });

  test('the rest joins on as text, as a point or as a section', () {
    expect(joinAnswer('', 'All.'), 'All.');
    expect(joinAnswer('One.', 'Two.'), 'One. Two.');
    expect(joinAnswer('- One.', '- Two.'), '- One.\n- Two.');
    expect(joinAnswer('1. One.', '2. Two.'), '1. One.\n2. Two.');
    expect(joinAnswer('One.', ''), 'One.');
    expect(joinAnswer('One.', '## Two'), 'One.\n\n## Two');
  });
}
