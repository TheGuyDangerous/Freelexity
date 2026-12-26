import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/google/google_fixture.dart';
import '../../../../helpers/google/google_parsing.dart';

import 'package:freelexity/models/search_result.dart';

void main() {
  test('reads organic results from the desktop layout', () {
    final results = parseGoogleWebResults(fixture('web_results.html'));

    expect(results.map((r) => r.url), [
      'https://flutter.dev/',
      'https://docs.flutter.dev/',
      'https://en.wikipedia.org/wiki/Flutter_(software)',
      'https://github.com/flutter/flutter',
      'https://developers.google.com/learn/pathways/intro-to-flutter',
      'https://medium.com/flutter/whats-new-in-flutter-fixture',
    ]);
    expect(
      results.every((r) => r.provider == SearchProviderType.google),
      isTrue,
    );
  });

  test('extracts title, snippet and date without the date prefix', () {
    final first = parseGoogleWebResults(fixture('web_results.html')).first;

    expect(first.title, 'Flutter - Build apps for any screen');
    expect(
      first.description,
      'Flutter transforms the entire app development process. Build, test, '
      'and deploy beautiful mobile, web, desktop, and embedded apps from a '
      'single codebase.',
    );
    expect(first.date, 'Nov 12, 2026');
  });

  test('decodes entities, collapses whitespace and reads older snippets', () {
    final results = parseGoogleWebResults(fixture('web_results.html'));
    final github = results[3];
    final medium = results[5];

    expect(
      github.title,
      'flutter/flutter: Flutter makes it easy and fast to build & ship apps',
    );
    expect(github.description, startsWith("Flutter is Google's SDK"));
    expect(github.date, isNull);
    expect(
      medium.description,
      'Performance improvements, new widgets and updated tooling, all in one release.',
    );
    expect(results[4].date, '3 days ago');
  });

  test(
    'skips ads, People also ask, sitelinks, duplicates and Google links',
    () {
      final urls = parseGoogleWebResults(fixture('web_results.html'))
          .map((r) => r.url)
          .join(' ');

      expect(urls, isNot(contains('googleadservices')));
      expect(urls, isNot(contains('example-qa.com')));
      expect(urls, isNot(contains('/get-started/install')));
      expect(urls, isNot(contains('/maps/')));
      expect(urls, isNot(contains('udm=2')));
      expect('https://flutter.dev/'.allMatches(urls), hasLength(1));
    },
  );
}
