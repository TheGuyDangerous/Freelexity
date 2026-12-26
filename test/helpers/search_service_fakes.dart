import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/groq_api_service.dart';
import 'package:freelexity/services/web_scraper_service.dart';

class FakeScraper implements WebScraperService {
  final void Function(String url)? onScrape;

  FakeScraper({this.onScrape});

  @override
  Future<String> scrapeContent(String url) async {
    onScrape?.call(url);
    return 'Content   of\n$url';
  }
}

class FakeGroq extends Fake implements GroqApiService {
  String? content;
  String? query;
  Exception? failure;

  @override
  Future<String> summarizeContent(String content, String userQuery) async {
    this.content = content;
    query = userQuery;
    if (failure != null) throw failure!;
    return 'A short answer.';
  }
}

const braveWebBody = {
  'web': {
    'results': [
      {
        'title': 'Flutter',
        'url': 'https://flutter.dev/',
        'description': 'Build <strong>apps</strong>.',
        'age': '2 days ago',
      },
      {'title': 'Dart', 'url': 'https://dart.dev/', 'description': 'Dart.'},
    ],
  },
};

const braveImagesBody = {
  'results': [
    {
      'source': 'flutter.dev',
      'thumbnail': {'src': 'https://imgs.search.brave.com/flutter.png'},
    },
  ],
};
