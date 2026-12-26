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
