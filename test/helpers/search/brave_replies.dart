import 'package:freelexity/services/search/brave/brave_search_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeBrave {
  final List<http.Request> requests = [];
  final List<Duration> sleeps = [];

  BraveSearchProvider provider(
    Future<http.Response> Function(http.Request request) handler, {
    String apiKey = 'test-key',
  }) {
    return BraveSearchProvider(
      apiKey: apiKey,
      client: MockClient((request) {
        requests.add(request);
        return handler(request);
      }),
      sleep: (duration) async => sleeps.add(duration),
    );
  }
}

const webBody = {
  'type': 'search',
  'web': {
    'type': 'search',
    'results': [
      {
        'title': 'Flutter - Build apps for any screen',
        'url': 'https://flutter.dev/',
        'description': '<strong>Flutter</strong> transforms the app development process &amp; more.',
        'age': 'November 12, 2026',
        'meta_url': {'hostname': 'flutter.dev'},
      },
      {
        'title': 'Dart',
        'url': 'https://dart.dev/',
        'description': 'Dart is a client-optimized language.',
      },
      {'title': 'No URL here', 'description': 'skipped'},
    ],
  },
};

const imagesBody = {
  'type': 'images',
  'results': [
    {
      'title': 'Flutter logo',
      'source': 'docs.flutter.dev',
      'thumbnail': {'src': 'https://imgs.search.brave.com/flutter.png'},
      'meta_url': {'favicon': 'https://imgs.search.brave.com/favicon.png'},
    },
    {
      'title': 'No thumbnail',
      'source': 'example.com',
      'thumbnail': {'src': ''},
    },
    {
      'title': 'Dart logo',
      'thumbnail': {'src': 'https://imgs.search.brave.com/dart.png'},
      'favicon': 'https://dart.dev/favicon.ico',
    },
  ],
};
