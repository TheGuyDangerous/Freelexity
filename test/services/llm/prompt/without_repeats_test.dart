import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/without_repeats.dart';

void main() {
  test('says the same thing only once', () {
    expect(
      withoutRepeats(
        'Valmiki wrote the Ramayana in Sanskrit.\n\n'
        'The Ramayana tells the story of Rama. Valmiki wrote the Ramayana.',
      ),
      'Valmiki wrote the Ramayana in Sanskrit.\n\n'
      'The Ramayana tells the story of Rama.',
    );
  });

  test('a paragraph with nothing new leaves no gap', () {
    expect(
      withoutRepeats('Bees make honey.\n\nBees make honey.\n\nWasps hunt.'),
      'Bees make honey.\n\nWasps hunt.',
    );
  });

  test('named points stay', () {
    const answer = 'Ghee has less lactose.\n\n- **Lactose:** Ghee has less.';
    expect(withoutRepeats(answer), answer);
  });

  test('the rest of a cut-off answer does not start over', () {
    expect(
      withoutRepeats(
        'Bees make honey. Wasps hunt flies.',
        written: 'Bees make honey [1].',
      ),
      'Wasps hunt flies.',
    );
  });
}
