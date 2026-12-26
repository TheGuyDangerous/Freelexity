import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/google/google_fixture.dart';
import '../../../../helpers/google/google_parsing.dart';

void main() {
  test('honours maxResults', () {
    final results = parseGoogleWebResults(
      fixture('web_results.html'),
      maxResults: 2,
    );
    expect(results.map((r) => r.title), [
      'Flutter - Build apps for any screen',
      'Flutter documentation',
    ]);
  });

  test('reads the basic HTML layout and unwraps /url?q= links', () {
    final results = parseGoogleWebResults(fixture('web_results_basic.html'));

    expect(results.map((r) => r.url), [
      'https://dart.dev/language/concurrency',
      'https://api.dart.dev/dart-isolate/Isolate-class.html',
      'https://medium.com/dartlang/dart-asynchronous-programming-isolates-and-event-loops-bffc3e296a6a?source=fixture',
    ]);
    expect(results.first.title, 'Concurrency in Dart');
    expect(
      results.first.description,
      startsWith('Dart supports concurrent programming'),
    );
    expect(results[1].date, 'Jan 9, 2026');
    expect(results[1].description, startsWith('An isolated Dart execution'));
  });

  test('returns nothing for a page without matches or without results', () {
    expect(parseGoogleWebResults(fixture('no_results.html')), isEmpty);
    expect(parseGoogleWebResults(fixture('captcha.html')), isEmpty);
    expect(parseGoogleWebResults(''), isEmpty);
  });

  test('finds the next link in both layouts', () {
    expect(hasNextGooglePage(fixture('web_results.html')), isTrue);
    expect(hasNextGooglePage(fixture('web_results_basic.html')), isTrue);
    expect(hasNextGooglePage(fixture('no_results.html')), isFalse);
  });
}
