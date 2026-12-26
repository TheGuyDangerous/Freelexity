import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/web_scraper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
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

  test('uses the default http client when none is injected', () async {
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
}
