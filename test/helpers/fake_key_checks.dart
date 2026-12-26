import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/groq_api_service.dart';
import 'package:freelexity/services/search_service.dart';

class KeyChecker {
  String goodBraveKey = 'BSA-good';
  String goodGroqKey = 'gsk_good';
  Object? braveError;
  final List<String> braveChecked = [];
  final List<String> groqChecked = [];

  late final SearchService search = FakeSearch(this);
  late final GroqApiService groq = FakeGroq(this);
}

class FakeSearch extends Fake implements SearchService {
  FakeSearch(this.keys);

  final KeyChecker keys;

  @override
  Future<bool> validateBraveApiKey(String apiKey) async {
    keys.braveChecked.add(apiKey);
    if (keys.braveError case final error?) throw error;
    return apiKey == keys.goodBraveKey;
  }
}

class FakeGroq extends Fake implements GroqApiService {
  FakeGroq(this.keys);

  final KeyChecker keys;

  @override
  Future<bool> validateApiKey(String apiKey) async {
    keys.groqChecked.add(apiKey);
    return apiKey == keys.goodGroqKey;
  }
}
