import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/answer_source.dart';
import 'package:freelexity/services/search/answer_content.dart';

void main() {
  test('numbers the sources as they are shown and skips empty ones', () {
    const text = 'Bees collect nectar and dry it with their wings.';
    final content = answerContent(const [
      AnswerSource(title: 'Honey', url: 'https://a.example/1', snippet: text),
      AnswerSource(
        title: 'How Do Bees Make Honey? | Science for Everybody',
        url: 'https://www.youtube.com/watch',
        snippet: 'How do bees make honey? Science for everybody',
      ),
      AnswerSource(title: 'Clip', url: 'https://b.example', snippet: 'Kids'),
      AnswerSource(
        title: 'News',
        url: 'https://d.example',
        snippet: '3 days ago — Beekeepers expect a good year for honey ...',
      ),
      AnswerSource(
        title: 'Hive',
        url: 'https://c.example/2',
        snippet: 'About bees.',
        content: 'Nectar is\nabout 80 % water, honey only 18 %.',
      ),
    ]);

    expect(
      content,
      '[1] Honey (a.example): $text\n'
      '[4] News (d.example, 3 days ago): '
      'Beekeepers expect a good year for honey\n'
      '[5] Hive (c.example): Nectar is about 80 % water, honey only 18 %.',
    );
  });

  test('a title with a bracket does not hide where the source comes from', () {
    final content = answerContent(const [
      AnswerSource(
        title: 'Interface (UPI): How It Works',
        url: 'https://a.example/1',
        snippet: 'Money moves between two banks at once.',
      ),
    ]);

    expect(
      content,
      '[1] Interface (UPI) How It Works (a.example): '
      'Money moves between two banks at once.',
    );
  });
}
