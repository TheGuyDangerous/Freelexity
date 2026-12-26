import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/photo/query/image_query_text.dart';

void main() {
  test('keeps a plain query as it is', () {
    expect(
      cleanImageQuery('golden retriever puppy care'),
      'golden retriever puppy care',
    );
  });

  test('drops quotes, labels, a trailing full stop and extra lines', () {
    expect(
      cleanImageQuery('"Monstera deliciosa care"'),
      'Monstera deliciosa care',
    );
    expect(
      cleanImageQuery('Query: Sony WH-1000XM5 review.'),
      'Sony WH-1000XM5 review',
    );
    expect(
      cleanImageQuery(
        '\n  Search query: **Golden Gate Bridge history**\nIt shows a bridge.',
      ),
      'Golden Gate Bridge history',
    );
  });

  test('drops reasoning in <think> tags', () {
    expect(
      cleanImageQuery(
        '<think>The photo shows a red panda.\nOk.</think>\nred panda habitat',
      ),
      'red panda habitat',
    );
  });

  test('cuts long answers at a word boundary', () {
    final long = List.filled(60, 'word').join(' ');
    final query = cleanImageQuery(long);

    expect(query.length, lessThanOrEqualTo(maxImageQueryLength));
    expect(query.endsWith('word'), isTrue);
  });
}
