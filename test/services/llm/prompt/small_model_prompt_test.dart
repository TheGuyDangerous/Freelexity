import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/small_model_prompt.dart';

void main() {
  const content =
      '[1] What is UPI? (razorpay.com, 8 Jan 2026): UPI moves ₹1,000 at once.\n'
      '[3] UPI limits (npci.org.in): The limit is 1/2 of 3.5 lakh.';

  test('shows the sources without titles and the question last', () {
    final prompt = smallModelPrompt(
      question: 'how does UPI work',
      content: content,
    );

    expect(
      prompt.user,
      startsWith(
        '[1] razorpay.com, 8 Jan 2026: UPI moves ₹1,000 at once.\n'
        '[3] npci.org.in: The limit is 1/2 of 3.5 lakh.\n\n'
        'Question: how does UPI work\n\n',
      ),
    );
    expect(prompt.user, endsWith('Write in English.'));
  });

  test('voice, Hindi and a hot phone get a few sentences', () {
    for (final prompt in [
      smallModelPrompt(question: 'how it works', content: '', isShort: true),
      smallModelPrompt(question: 'यह कैसे काम करता है', content: ''),
    ]) {
      expect(
        prompt.grammar,
        startsWith('root ::= sentence (" " sentence){0,3}\n'),
      );
      expect(prompt.user, contains('one to three full sentences'));
    }
  });

  test('Hindi letters are only allowed in a Hindi answer', () {
    final hindi = smallModelPrompt(question: 'यह क्या है', content: '');
    final mixed = smallModelPrompt(question: 'yeh kya hai', content: '');

    expect(hindi.grammar, contains(r'\u0900'));
    expect(hindi.user, endsWith('Write in Hindi.'));
    expect(mixed.grammar, isNot(contains(r'\u0900')));
    expect(mixed.user, endsWith('Write in English.'));
  });

  test('continues from the end of what is written', () {
    final prompt = smallModelPrompt(
      question: 'how does UPI work',
      content: content,
      written: 'start ${'x' * 1200}',
    );

    expect(prompt.user, contains('The answer so far:\nxxx'));
    expect(prompt.user, contains('Write only what is still missing'));
  });
}
