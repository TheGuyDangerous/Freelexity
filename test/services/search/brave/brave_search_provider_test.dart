import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/search/brave_replies.dart';
import '../../../helpers/search/json_replies.dart';
import '../../../helpers/l10n/l10n.dart';

void main() {
  late FakeBrave server;

  setUp(() => server = FakeBrave());

  test(
    'sends the key and an encoded query, returns plain-text results',
    () async {
      final provider = server.provider((_) async => jsonReply(webBody));

      final results = await provider.search('flutter & dart?', maxResults: 5);

      final request = server.requests.single;
      expect(request.url.host, 'api.search.brave.com');
      expect(request.url.path, '/res/v1/web/search');
      expect(request.url.queryParameters, {
        'q': 'flutter & dart?',
        'count': '5',
        'search_lang': 'en',
      });
      expect(request.headers['X-Subscription-Token'], 'test-key');

      expect(results.map((r) => r.toMap()).first, {
        'title': 'Flutter - Build apps for any screen',
        'url': 'https://flutter.dev/',
        'description': 'Flutter transforms the app development process & more.',
        'date': 'November 12, 2026',
        'favicon':
            'https://www.google.com/s2/favicons?domain=flutter.dev&sz=64',
        'provider': 'brave',
      });
      expect(results.map((r) => r.url), [
        'https://flutter.dev/',
        'https://dart.dev/',
      ]);
    },
  );

  test('asks for results in the app language', () async {
    useLocale('hi');
    final provider = server.provider((_) async => jsonReply(webBody));

    await provider.search('ताज महल');
    await provider.searchImages('ताज महल');

    expect(server.requests.map((r) => r.url.queryParameters['search_lang']), [
      'hi',
      'hi',
    ]);
  });

  test('a response without web results is an empty list', () async {
    final provider = server.provider(
      (_) async => jsonReply({'type': 'search'}),
    );
    expect(await provider.search('nothing'), isEmpty);
  });

  test('true only when Brave answers 200', () async {
    expect(
      await server.provider((_) async => jsonReply(webBody)).validateApiKey(),
      isTrue,
    );
    expect(
      await server.provider((_) async => jsonReply({}, 401)).validateApiKey(),
      isFalse,
    );
    expect(
      await server
          .provider((_) async => jsonReply(webBody), apiKey: '')
          .validateApiKey(),
      isFalse,
    );
  });
}
