import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/search/scraper_returning.dart';

void main() {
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

  test('falls back to <article>, then #content, then the whole body', () async {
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
}
