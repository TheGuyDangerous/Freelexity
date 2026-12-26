import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';
import 'package:freelexity/services/search/search_service.dart';

class KeyChecker {
  String goodBraveKey = 'BSA-good';
  String goodGroqKey = 'gsk_good';
  Object? braveError;
  final List<String> braveChecked = [];
  final List<String> groqChecked = [];

  late final SearchService search = BraveKeyCheck(this);
  late final GroqApiService groq = GroqKeyCheck(this);
}

class BraveKeyCheck extends Fake implements SearchService {
  BraveKeyCheck(this.keys);

  final KeyChecker keys;

  @override
  Future<bool> validateBraveApiKey(String apiKey) async {
    keys.braveChecked.add(apiKey);
    if (keys.braveError case final error?) throw error;
    return apiKey == keys.goodBraveKey;
  }
}

class GroqKeyCheck extends Fake implements GroqApiService {
  GroqKeyCheck(this.keys);

  final KeyChecker keys;

  @override
  Future<bool> validateApiKey(String apiKey) async {
    keys.groqChecked.add(apiKey);
    return apiKey == keys.goodGroqKey;
  }
}
