import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';

class GroqKeyCheck extends Fake implements GroqApiService {
  Object? error;
  final List<String> checked = [];

  @override
  Future<bool> validateApiKey(String apiKey) async {
    checked.add(apiKey);
    if (error case final error?) throw error;
    return apiKey == 'gsk_good';
  }
}
