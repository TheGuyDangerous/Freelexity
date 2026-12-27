import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/prompt/question_language.dart';

import '../../../helpers/l10n/l10n.dart';

void main() {
  for (final (question, language) in [
    ('how do bees make honey', 'English'),
    ('difference between ghee and butter', 'English'),
    ('टीके कैसे काम करते हैं', 'Hindi'),
    ('UPI कैसे काम करता है', 'Hindi'),
    ('UPI kaise kaam karta hai', hinglish),
    ('last cricket world cup kisne jeeta tha', hinglish),
    ('cómo funcionan las vacunas', 'Spanish'),
    ('cuál es la diferencia entre ghee y mantequilla', 'Spanish'),
    ('comment les abeilles font du miel', 'French'),
    ('quelle est la capitale de la Mongolie', 'French'),
  ]) {
    test('answers "$question" in $language', () {
      useLocale('fr');
      expect(languageOf(question), language);
    });
  }

  test('a question without common words is answered in the app language', () {
    expect(languageOf('jaguar'), 'English');
    useLocale('hi');
    expect(languageOf('jaguar'), 'Hindi');
    expect(languageOf('how fast is a jaguar'), 'English');
  });
}
