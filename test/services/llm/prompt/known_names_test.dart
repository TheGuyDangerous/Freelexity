import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/known_names.dart';

void main() {
  const known =
      '[1] a: Ulaanbaatar is the capital of Mongolia. Tata makes cars';

  test('drops a sentence with a name no source has', () {
    expect(
      withKnownNames(
        'Ulaanbaatar is the capital. It was founded by Genghis Khan.',
        known,
      ),
      'Ulaanbaatar is the capital.',
    );
    expect(withKnownNames('A bank (Kotak) pays.', known), isEmpty);
  });

  test('keeps other forms of a name and words that only look like one', () {
    for (final answer in [
      'It lies on the Mongolian plateau.',
      'Jaguar belongs to Tata Motors.',
      'Packing list: Include a map.',
      'The UN and the EU agree.',
    ]) {
      expect(withKnownNames(answer, known), answer);
    }
  });
}
