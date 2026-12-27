import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/known_numbers.dart';

void main() {
  test('a thousand written with a gap is one number', () {
    const known = 'It is 19,336 feet high. The wall fell in 1989.';

    for (final answer in ['It is 19, 336 feet high.', 'In 1989, 100 ran.']) {
      expect(withKnownNumbers(answer, known), answer);
    }
    expect(withKnownNumbers('About 100, 000 people left.', known), isEmpty);
    expect(withKnownNumbers('About 100 000 people left.', known), isEmpty);
  });
}
