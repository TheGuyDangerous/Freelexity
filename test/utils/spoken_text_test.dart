import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/spoken_text.dart';

void main() {
  group('toSpokenText', () {
    test('drops markdown emphasis, headings and code marks', () {
      expect(
        toSpokenText('## Answer\n**Paris** is the _capital_ of `France`.'),
        'Answer. Paris is the capital of France.',
      );
    });

    test('reads list items as separate sentences', () {
      expect(
        toSpokenText(
          'Key facts:\n- Population 2.1 million\n* Founded in '
          'the 3rd century BC\n1. Home of the Louvre',
        ),
        'Key facts: Population 2.1 million. Founded in the 3rd century BC. '
        'Home of the Louvre.',
      );
    });

    test('keeps link text and drops urls and citation numbers', () {
      expect(
        toSpokenText(
          'See [the official site](https://paris.fr) for more [1][2, 3].',
        ),
        'See the official site for more.',
      );
    });

    test('reads a table row by row', () {
      expect(
        toSpokenText('| Cat | Speed |\n|---|---|\n| Jaguar | 80 km/h |'),
        'Cat, Speed. Jaguar, 80 km/h.',
      );
    });

    test('leaves underscores inside words alone', () {
      expect(toSpokenText('Use my_variable here.'), 'Use my_variable here.');
    });

    test('returns an empty string for a blank summary', () {
      expect(toSpokenText('  \n\n '), '');
    });

    test('stops at a sentence end before the length limit', () {
      const summary =
          'First sentence is here. Second one follows. '
          'Third sentence makes it too long.';

      expect(
        toSpokenText(summary, maxChars: 50),
        'First sentence is here. Second one follows.',
      );
    });

    test('cuts one very long sentence at a word boundary', () {
      final spoken = toSpokenText(
        'This single sentence keeps going and going without any stop',
        maxChars: 30,
      );

      expect(spoken, 'This single sentence keeps…');
      expect(spoken.length, lessThanOrEqualTo(31));
    });
  });
}
