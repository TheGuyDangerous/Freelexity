import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A scraper whose HTTP client always answers with [html] and [status].
WebScraperService scraperReturning(String html, {int status = 200}) {
  return WebScraperService(
    client: MockClient((_) async => http.Response(html, status)),
  );
}

void main() {
  group('WebScraperService.scrapeContent', () {
    test('sends a GET request to the given URL', () async {
      late http.Request sent;
      final scraper = WebScraperService(
        client: MockClient((request) async {
          sent = request;
          return http.Response('<p>ok</p>', 200);
        }),
      );

      await scraper.scrapeContent('https://example.com/article?id=7');

      expect(sent.method, 'GET');
      expect(sent.url, Uri.parse('https://example.com/article?id=7'));
    });

    test('joins the paragraphs inside <main> with blank lines', () async {
      final scraper = scraperReturning('''
        <html><body>
          <p>Outside main</p>
          <main><p>First</p><div><p>Second</p></div></main>
        </body></html>''');

      expect(
        await scraper.scrapeContent('https://example.com'),
        'First\n\nSecond',
      );
    });

    test(
      'falls back to <article>, then #content, then the whole body',
      () async {
        expect(
          await scraperReturning('<p>Body</p><article><p>Article</p></article>')
              .scrapeContent('https://example.com'),
          'Article',
        );
        expect(
          await scraperReturning(
            '<p>Body</p><div id="content"><p>Content</p></div>',
          ).scrapeContent('https://example.com'),
          'Content',
        );
        expect(
          await scraperReturning('<div><p>One</p></div><p>Two</p>')
              .scrapeContent('https://example.com'),
          'One\n\nTwo',
        );
      },
    );

    test('drops scripts, styles, navigation, headers and footers', () async {
      final scraper = scraperReturning('''
        <html><head><style>p { color: red; }</style></head><body>
          <header><p>Site header</p></header>
          <nav><p>Menu</p></nav>
          <script>var p = "<p>script</p>";</script>
          <p>Real text</p>
          <footer><p>Copyright</p></footer>
        </body></html>''');

      expect(await scraper.scrapeContent('https://example.com'), 'Real text');
    });

    test('returns the trimmed text when there are no paragraphs', () async {
      final scraper = scraperReturning(
        '<main>\n   Just some <b>bold</b> text   \n</main><script>x()</script>',
      );

      expect(
        await scraper.scrapeContent('https://example.com'),
        'Just some bold text',
      );
    });

    test('reports a document without a body', () async {
      final scraper = scraperReturning(
        '<html><frameset><frame src="a.html"></frameset></html>',
      );

      expect(
        await scraper.scrapeContent('https://example.com'),
        'No content found',
      );
    });

    test('reads a UTF-8 page whose Content-Type names no charset', () async {
      // Many servers send a bare "text/html" and declare the charset only in
      // a <meta> tag. package:http falls back to latin1 for such bodies.
      final scraper = WebScraperService(
        client: MockClient(
          (_) async => http.Response.bytes(
            utf8.encode('<meta charset="utf-8"><p>Café – crème brûlée</p>'),
            200,
            headers: {'content-type': 'text/html'},
          ),
        ),
      );

      expect(
        await scraper.scrapeContent('https://example.com'),
        'Café – crème brûlée',
      );
    });

    test(
      'still reads a latin1 page whose Content-Type names no charset',
      () async {
        final scraper = WebScraperService(
          client: MockClient(
            (_) async => http.Response.bytes(
              latin1.encode('<p>Café</p>'),
              200,
              headers: {'content-type': 'text/html'},
            ),
          ),
        );

        expect(await scraper.scrapeContent('https://example.com'), 'Café');
      },
    );

    test('uses the charset named in the Content-Type', () async {
      final scraper = WebScraperService(
        client: MockClient(
          (_) async => http.Response.bytes(
            latin1.encode('<p>Crème</p>'),
            200,
            headers: {'content-type': 'text/html; charset=ISO-8859-1'},
          ),
        ),
      );

      expect(await scraper.scrapeContent('https://example.com'), 'Crème');
    });

    test('reports the status code of a failed request', () async {
      final scraper = scraperReturning('Not here', status: 404);

      expect(
        await scraper.scrapeContent('https://example.com'),
        'Failed to load page: 404',
      );
    });

    test('turns a network error into a message instead of throwing', () async {
      final scraper = WebScraperService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );

      final text = await scraper.scrapeContent('https://example.com');

      expect(text, startsWith('Error scraping content: '));
      expect(text, contains('offline'));
    });

    test('uses the default http client when none is injected', () async {
      // runWithClient hands this client to the top-level http functions,
      // which is what the app uses, as it never passes a client.
      final sent = <http.Request>[];

      final text = await http.runWithClient(
        () => WebScraperService().scrapeContent('https://example.com/default'),
        () => MockClient((request) async {
          sent.add(request);
          return http.Response('<p>Default client</p>', 200);
        }),
      );

      expect(sent.single.method, 'GET');
      expect(sent.single.url, Uri.parse('https://example.com/default'));
      expect(text, 'Default client');
    });
  });

  group('WebScraperService.isFailure', () {
    test('recognises every placeholder scrapeContent returns', () async {
      final placeholders = [
        await scraperReturning(
          'Not here',
          status: 403,
        ).scrapeContent('https://example.com'),
        await WebScraperService(
          client: MockClient(
            (_) async => throw const SocketException('offline'),
          ),
        ).scrapeContent('https://example.com'),
        await scraperReturning(
          '<html><frameset><frame src="a.html"></frameset></html>',
        ).scrapeContent('https://example.com'),
      ];

      for (final text in placeholders) {
        expect(WebScraperService.isFailure(text), isTrue, reason: text);
      }
    });

    test('does not mistake page text for a placeholder', () async {
      final text = await scraperReturning(
        '<p>The page could not be loaded? No content found here.</p>',
      ).scrapeContent('https://example.com');

      expect(WebScraperService.isFailure(text), isFalse);
      expect(
        WebScraperService.isFailure('The jaguar is a large cat.'),
        isFalse,
      );
      expect(WebScraperService.isFailure(''), isFalse);
    });
  });
}
