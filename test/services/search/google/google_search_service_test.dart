import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/google/google_search_service.dart';
import 'package:http/testing.dart';

import '../../../helpers/google/fake_google.dart';
import '../../../helpers/google/google_fixture.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  late FakeGoogle fake;

  setUp(() => fake = FakeGoogle());

  test('returns parsed results and asks for English results', () async {
    final google = fake.service((_) async => html(fixture('web_results.html')));

    final results = await google.search('flutter framework', maxResults: 3);

    expect(results.map((r) => r.title), [
      'Flutter - Build apps for any screen',
      'Flutter documentation',
      'Flutter (software) - Wikipedia',
    ]);
    expect(fake.requests, hasLength(1));
    final url = fake.requests.single.url;
    expect(url.host, 'www.google.com');
    expect(url.path, '/search');
    expect(url.queryParameters, {'q': 'flutter framework', 'hl': 'en'});
  });

  test('asks for results in the app language', () async {
    useLocale('es');
    final google = GoogleSearchService(
      client: MockClient((request) async {
        fake.requests.add(request);
        return html(fixture('web_results.html'));
      }),
      sleep: (_) async {},
    );

    await google.search('velocidad del jaguar', maxResults: 1);

    expect(fake.requests.single.url.queryParameters['hl'], 'es');
    expect(
      fake.requests.single.headers['Accept-Language'],
      'es-ES,es;q=0.9,en;q=0.8',
    );
  });

  test('asks Google Images and limits the results', () async {
    final google = fake.service(
      (_) async => html(fixture('image_results.html')),
    );

    final images = await google.searchImages('flutter logo', maxResults: 2);

    expect(fake.requests.single.url.queryParameters, {
      'q': 'flutter logo',
      'hl': 'en',
      'udm': '2',
    });
    expect(images.map((i) => i.websiteName), [
      'docs.flutter.dev',
      'wikipedia.org',
    ]);
  });
}
