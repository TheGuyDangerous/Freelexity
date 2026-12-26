import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';

class SlowRelatedQuestions extends Fake implements RelatedQuestionsService {
  late Completer<List<String>> reply;
  ValueChanged<List<String>>? onFound;

  @override
  Future<List<String>> generate({
    required String query,
    required String summary,
    List<String> found = const [],
    ValueChanged<List<String>>? onFound,
  }) {
    this.onFound = onFound;
    return (reply = Completer()).future;
  }
}
