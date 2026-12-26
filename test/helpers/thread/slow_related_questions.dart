import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/related_questions_service.dart';

class SlowRelatedQuestions extends Fake implements RelatedQuestionsService {
  Completer<List<String>> reply = Completer();

  @override
  Future<List<String>> generate({
    required String query,
    required String summary,
  }) => reply.future;
}
