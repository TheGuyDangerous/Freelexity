import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/utils/writable_markdown.dart';

void main() {
  for (final (written, shown) in [
    ('Bees **make', 'Bees **make**'),
    ('Bees **', 'Bees'),
    ('Bees *make', 'Bees *make*'),
    ('2 * 3 is 6', '2 * 3 is 6'),
    ('Run `flutter', 'Run `flutter`'),
    ('* one **two', '* one **two**'),
    ('Bees\n-', 'Bees'),
    ('Bees\n##', 'Bees'),
    ('Bees\n2.', 'Bees'),
    ('See [Britannica](https://www.br', 'See Britannica'),
    ('See [Britan', 'See Britan'),
    ('A fact [1]', 'A fact [1]'),
    ('A fact [1', 'A fact'),
    ('```dart\nmain()', '```dart\nmain()\n```'),
    ('Text\n\n| A | B |\n| --', 'Text\n'),
    ('| A | B |\n| --- | --- |', '| A | B |\n| --- | --- |'),
    ('| A | B |\n| --- | --- |\n| 1 | 2', '| A | B |\n| --- | --- |'),
    ('| A | B |\n| --- | --- |\n| 1 |', '| A | B |\n| --- | --- |'),
  ]) {
    test('shows "${written.replaceAll('\n', '/')}" as valid Markdown', () {
      expect(writableMarkdown(written), shown);
    });
  }
}
