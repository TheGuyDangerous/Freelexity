import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/web_scraper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('reads a UTF-8 page whose Content-Type names no charset', () async {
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
}
