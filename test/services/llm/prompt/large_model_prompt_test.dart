import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/large_model_prompt.dart';

void main() {
  test('asks for three to four paragraphs, for a single fact too', () {
    final prompt = largeModelPrompt(question: 'who owns it', content: 'page');

    expect(prompt.system, contains('at least three to four full paragraphs'));
    expect(prompt.system, contains('also when the question asks for a single'));
    expect(prompt.user, isNot(contains('two to four sentences')));
  });

  test('voice answers stay short', () {
    final prompt = largeModelPrompt(
      question: 'who owns it',
      content: 'page',
      isShort: true,
    );

    expect(prompt.user, contains('Answer in two to four sentences'));
  });
}
