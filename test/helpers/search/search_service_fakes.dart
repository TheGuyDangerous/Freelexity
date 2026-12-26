import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';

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
