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

      expect(await scraper.scrapeContent('https://example.com'), 'First\n\nSecond');
    });

    test('falls back to <article>, then #content, then the whole body', () async {
      expect(
        await scraperReturning('<p>Body</p><article><p>Article</p></article>')
            .scrapeContent('https://example.com'),
        'Article',
      );
      expect(
        await scraperReturning('<p>Body</p><div id="content"><p>Content</p></div>')
            .scrapeContent('https://example.com'),
        'Content',
      );
      expect(
        await scraperReturning('<div><p>One</p></div><p>Two</p>')
            .scrapeContent('https://example.com'),
        'One\n\nTwo',
      );
    });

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
          '<main>\n   Just some <b>bold</b> text   \n</main><script>x()</script>');

      expect(await scraper.scrapeContent('https://example.com'), 'Just some bold text');
    });

    test('reports a document without a body', () async {
      final scraper = scraperReturning(
          '<html><frameset><frame src="a.html"></frameset></html>');

      expect(await scraper.scrapeContent('https://example.com'), 'No content found');
    });

    test('reports the status code of a failed request', () async {
      final scraper = scraperReturning('Not here', status: 404);

      expect(await scraper.scrapeContent('https://example.com'), 'Failed to load page: 404');
    });

    test('turns a network error into a message instead of throwing', () async {
      final scraper = WebScraperService(
        client: MockClient((_) async => throw const SocketException('offline')),
      );

      final text = await scraper.scrapeContent('https://example.com');

      expect(text, startsWith('Error scraping content: '));
      expect(text, contains('offline'));
    });
  });
}
