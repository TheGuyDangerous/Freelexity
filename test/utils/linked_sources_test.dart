import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/linked_sources.dart';

void main() {
  for (final (what, text, expected) in [
    ('one', 'Bees dance [2].', r'Bees dance [\[2\]](source:2).'),
    ('two', 'It is [1][3].', r'It is [\[1\]](source:1) [\[3\]](source:3).'),
    ('a list', 'So [1, 2].', r'So [\[1\]](source:1) [\[2\]](source:2).'),
    ('one that does not exist', 'So it is [9].', 'So it is.'),
    ('a real link', 'See [1](https://a.b).', 'See [1](https://a.b).'),
    ('code', 'Use `a[1]` here.', 'Use `a[1]` here.'),
    ('a block of code', '```\na[1]\n```', '```\na[1]\n```'),
  ]) {
    test('links source marks: $what', () {
      expect(linkedSources(text, 3), expected);
    });
  }

  test('knows which source a link opens', () {
    expect(linkedSource('source:3'), 3);
    expect(linkedSource('https://a.b'), isNull);
    expect(linkedSource(null), isNull);
  });
}
