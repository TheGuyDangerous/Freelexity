import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/known_numbers.dart';

void main() {
  const known =
      '[1] a: Ghee has 120 calories, 99.5% fat. UPI: ₹1,00,000 in 2016';

  test('drops sentences with numbers no source has', () {
    expect(
      withKnownNumbers(
        'Ghee has 120 calories. Butter has 87. It melts.',
        known,
      ),
      'Ghee has 120 calories. It melts.',
    );
    expect(withKnownNumbers('It was in 1955.', known), isEmpty);
    expect(withKnownNumbers('Dr. Salk made it in 1955.', known), isEmpty);
  });

  test('keeps numbers written differently and small everyday ones', () {
    const answer =
        'The limit is 100000 since 2016. Wait 5 minutes or 24 hours.';
    expect(withKnownNumbers(answer, known), answer);
  });

  test('drops a point, empties a table cell and leaves code alone', () {
    expect(
      withKnownNumbers('1. **Fat:** 99.5%.\n2. **Heat:** up to 250 °C.', known),
      '1. **Fat:** 99.5%.',
    );
    expect(
      withKnownNumbers('| **Calories** | 120 | about 87 |', known),
      '| **Calories** | 120 | – |',
    );
    const code = '```python\nwait(3600)\n```';
    expect(withKnownNumbers(code, known), code);
  });

  test('the points that stay are counted from one', () {
    expect(
      withKnownNumbers('1. It is 87.\n2. Heat it.\n3. Eat it.', known),
      '1. Heat it.\n2. Eat it.',
    );
  });

  test('a heading does not stay without its text', () {
    expect(
      withKnownNumbers(
        'Ghee is fat.\n\n## Smoke point\n\nIt is 250 °C.',
        known,
      ),
      'Ghee is fat.',
    );
  });
}
