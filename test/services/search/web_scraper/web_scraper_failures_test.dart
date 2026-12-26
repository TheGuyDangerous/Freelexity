import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/web_scraper_service.dart';
import 'package:http/testing.dart';

import '../../../helpers/search/scraper_returning.dart';

void main() {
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

  test('recognises every placeholder scrapeContent returns', () async {
    final placeholders = [
      await scraperReturning(
        'Not here',
        status: 403,
      ).scrapeContent('https://example.com'),
      await WebScraperService(
        client: MockClient((_) async => throw const SocketException('offline')),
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
    expect(WebScraperService.isFailure('The jaguar is a large cat.'), isFalse);
    expect(WebScraperService.isFailure(''), isFalse);
  });
}
