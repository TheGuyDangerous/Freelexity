// The pages under test/fixtures/google/ are hand-written copies of the markup
// Google serves (desktop results, the older "basic HTML" results, Google
// Images, and the CAPTCHA, consent and "enable JavaScript" interstitials).
// They are trimmed and carry no real session tokens or location data.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/google_search_parser.dart';
import 'package:freelexity/services/search_provider.dart';

String fixture(String name) =>
    File('test/fixtures/google/$name').readAsStringSync();

void main() {
  group('parseGoogleWebResults', () {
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
  });

  group('hasNextGooglePage', () {
    test('finds the next link in both layouts', () {
      expect(hasNextGooglePage(fixture('web_results.html')), isTrue);
      expect(hasNextGooglePage(fixture('web_results_basic.html')), isTrue);
      expect(hasNextGooglePage(fixture('no_results.html')), isFalse);
    });
  });

  group('parseGoogleImageResults', () {
    test('reads thumbnails and source sites from image tiles', () {
      final images = parseGoogleImageResults(fixture('image_results.html'));

      expect(images.map((i) => i.toMap()), [
        {
          'url': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcFixture1&s',
          'websiteName': 'docs.flutter.dev',
          'favicon': 'https://www.google.com/s2/favicons?domain=docs.flutter.dev&sz=64',
        },
        {
          'url': 'https://encrypted-tbn1.gstatic.com/images?q=tbn:ANd9GcFixture2&s',
          'websiteName': 'wikipedia.org',
          'favicon':
              'https://www.google.com/s2/favicons?domain=wikipedia.org&sz=64',
        },
        {
          'url': 'https://encrypted-tbn3.gstatic.com/images?q=tbn:ANd9GcFixture5&s',
          'websiteName': 'pub.dev',
          'favicon': 'https://www.google.com/s2/favicons?domain=pub.dev&sz=64',
        },
      ]);
    });

    test('reads basic HTML tiles, /url?q= sources and imgres links', () {
      final images = parseGoogleImageResults(
        fixture('image_results_basic.html'),
      );

      expect(images.map((i) => i.url), [
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcBasic1&s',
        'https://encrypted-tbn1.gstatic.com/images?q=tbn:ANd9GcBasic2&s',
        'https://photos.example.org/bridge-fog.jpg',
      ]);
      expect(images.map((i) => i.websiteName), [
        'en.wikipedia.org',
        'nps.gov',
        'photos.example.org',
      ]);
    });

    test('falls back to full-size URLs in script data', () {
      final images = parseGoogleImageResults(
        fixture('image_results_script_only.html'),
      );

      expect(images.map((i) => i.url), [
        'https://cdn.example.net/photos/aurora-lake.jpg?w=1600',
        'https://images.example.org/green-aurora.webp',
      ]);
      expect(images.map((i) => i.websiteName), [
        'cdn.example.net',
        'images.example.org',
      ]);
    });

    test('honours maxResults and skips Google logos and icons', () {
      final images = parseGoogleImageResults(
        fixture('image_results.html'),
        maxResults: 1,
      );
      expect(images, hasLength(1));

      final all = parseGoogleImageResults(fixture('image_results.html'));
      for (final image in all) {
        expect(image.url, isNot(contains('favicon')));
        expect(image.url, isNot(contains('branding')));
        expect(image.url, isNot(startsWith('data:')));
      }
    });

    test('returns nothing for interstitial pages', () {
      expect(
        parseGoogleImageResults(fixture('enable_javascript.html')),
        isEmpty,
      );
      expect(parseGoogleImageResults(fixture('consent.html')), isEmpty);
    });
  });

  group('detectGoogleBlockPage', () {
    test('recognises each interstitial', () {
      expect(
        detectGoogleBlockPage(fixture('captcha.html')),
        SearchBlockReason.captcha,
      );
      expect(
        detectGoogleBlockPage(fixture('unusual_traffic.html')),
        SearchBlockReason.unusualTraffic,
      );
      expect(
        detectGoogleBlockPage(fixture('consent.html')),
        SearchBlockReason.consent,
      );
      expect(
        detectGoogleBlockPage(fixture('enable_javascript.html')),
        SearchBlockReason.unsupportedClient,
      );
      expect(
        detectGoogleBlockPage(fixture('unsupported_browser.html')),
        SearchBlockReason.unsupportedClient,
      );
      expect(
        detectGoogleBlockPage(fixture('forbidden.html')),
        SearchBlockReason.unsupportedClient,
      );
    });

    test('recognises the pages in the app language too', () {
      // With hl=es Google writes these pages in Spanish; their help links
      // stay the same.
      final unusual = fixture('unusual_traffic.html')
          .replaceAll("We're sorry...", 'Lo sentimos...')
          .replaceAll(
            'your computer or network may be sending automated queries',
            'es posible que tu ordenador o tu red estén enviando consultas '
                'automatizadas',
          );
      final unsupported = fixture('unsupported_browser.html')
          .replaceAll(
            'Your browser is not supported anymore.',
            'Tu navegador ya no es compatible.',
          )
          .replaceAll('Update your browser', 'Actualiza tu navegador');

      expect(unusual, isNot(contains('automated queries')));
      expect(unsupported, isNot(contains('not supported anymore')));
      expect(detectGoogleBlockPage(unusual), SearchBlockReason.unusualTraffic);
      expect(
        detectGoogleBlockPage(unsupported),
        SearchBlockReason.unsupportedClient,
      );
    });

    test('leaves real result pages alone', () {
      for (final page in [
        'web_results.html',
        'web_results_basic.html',
        'image_results.html',
        'image_results_basic.html',
        'image_results_script_only.html',
        'no_results.html',
      ]) {
        expect(detectGoogleBlockPage(fixture(page)), isNull, reason: page);
      }
    });

    test('a result that quotes the CAPTCHA page is not a block', () {
      final page = [
        '<div id="search"><div id="rso"><div class="g">',
        '<a href="https://example.com/why"><h3>Why Google says "unusual ',
        'traffic from your computer network"</h3></a>',
        '<div class="VwiC3b">Explains the g-recaptcha challenge.</div>',
        '</div></div></div>',
      ].join();
      expect(detectGoogleBlockPage(page), isNull);
      expect(parseGoogleWebResults(page).single.url, 'https://example.com/why');
    });
  });

  group('single-parse page functions', () {
    test('parseGoogleWebPage returns results and the next link together', () {
      final page = parseGoogleWebPage(
        fixture('web_results.html'),
        maxResults: 3,
      );
      expect(page.blockReason, isNull);
      expect(page.hasNextPage, isTrue);
      expect(page.results.map((r) => r.url), [
        'https://flutter.dev/',
        'https://docs.flutter.dev/',
        'https://en.wikipedia.org/wiki/Flutter_(software)',
      ]);
    });

    test('parseGoogleWebPage reports a block instead of results', () {
      final page = parseGoogleWebPage(fixture('captcha.html'));
      expect(page.blockReason, SearchBlockReason.captcha);
      expect(page.results, isEmpty);
      expect(page.hasNextPage, isFalse);
    });

    test('parseGoogleImagePage returns images or the block reason', () {
      final images = parseGoogleImagePage(fixture('image_results_basic.html'));
      expect(images.blockReason, isNull);
      expect(images.results, hasLength(3));

      final blocked = parseGoogleImagePage(fixture('consent.html'));
      expect(blocked.blockReason, SearchBlockReason.consent);
      expect(blocked.results, isEmpty);
    });
  });

  group('resolveGoogleLink', () {
    test('unwraps redirects and keeps external links', () {
      expect(
        resolveGoogleLink('/url?q=https://dart.dev/&sa=U'),
        'https://dart.dev/',
      );
      expect(
        resolveGoogleLink(
          'https://www.google.com/url?url=https://pub.dev/packages/http&sa=t',
        ),
        'https://pub.dev/packages/http',
      );
      expect(
        resolveGoogleLink('https://support.google.com/websearch'),
        'https://support.google.com/websearch',
      );
    });

    test('drops Google search pages, anchors and odd schemes', () {
      expect(resolveGoogleLink('/search?q=dart'), isNull);
      expect(
        resolveGoogleLink('https://www.google.co.uk/search?q=dart'),
        isNull,
      );
      expect(resolveGoogleLink('https://maps.google.com/?q=cafe'), isNull);
      expect(resolveGoogleLink('/url?q=/search%3Fq%3Ddart'), isNull);
      expect(resolveGoogleLink('#'), isNull);
      expect(resolveGoogleLink('javascript:void(0)'), isNull);
      expect(resolveGoogleLink(null), isNull);
    });
  });
}
