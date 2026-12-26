import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';

class SlowRelatedQuestions extends Fake implements RelatedQuestionsService {
  late Completer<List<String>> reply;

  @override
  Future<List<String>> generate({
    required String query,
    required String summary,
  }) => (reply = Completer()).future;
}
