import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/question_topic.dart';

void main() {
  test('knows a text about the question from one that shares a word', () {
    final topic = QuestionTopic(
      'how much does a train from Delhi to Pune cost',
    );

    expect(topic.isIn('Trains from Delhi to Pune take a day'), isTrue);
    expect(topic.isIn('The best street food in Delhi'), isFalse);
  });

  test('short names and other endings count', () {
    expect(QuestionTopic('what is UPI').isIn('UPI moves money'), isTrue);
    expect(QuestionTopic('who owns Antarctica').isIn('Antarctic law'), isTrue);
  });
}
