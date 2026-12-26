import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_service.dart';

class KeyChecker {
  String goodBraveKey = 'BSA-good';
  Object? braveError;
  final List<String> braveChecked = [];

  late final SearchService search = BraveKeyCheck(this);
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
