import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/google/fake_google_browser.dart';
import '../../../helpers/google/google_pages.dart';

void main() {
  test('remembers what people also ask about a question', () async {
    final google = FakeGoogleBrowser();
    google.pages.add({
      ...resultsPage(),
      'questions': ['Is it fast?', 'Is it big?'],
    });

    await google.service.search('jaguar');

    expect(google.service.questionsAbout('jaguar'), [
      'Is it fast?',
      'Is it big?',
    ]);
    expect(google.service.questionsAbout('tiger'), isEmpty);
  });
}
