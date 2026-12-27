import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/leading_numbers.dart';

void main() {
  test('takes the source numbers in front of the sentences away', () {
    expect(
      withoutLeadingNumbers('Yes.\n\n[1] Bees dance. [12] They hum.'),
      'Yes.\n\nBees dance. They hum.',
    );
  });

  test('never shows half a number while it is being written', () {
    for (final end in ['[', '[1', '[1]', '[1] ']) {
      expect(withoutLeadingNumbers('Bees dance. $end'), 'Bees dance. ');
    }
  });

  test('leaves lists in code and numbers behind a sentence alone', () {
    for (final text in ['a = [1, 2]', 'print(a[0] + 1)', 'Bees hum [1].']) {
      expect(withoutLeadingNumbers(text), text);
    }
  });
}
