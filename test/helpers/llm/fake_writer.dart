import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

class FakeWriter extends Fake implements SummarizationProvider {
  String? content;
  String? query;
  Exception? failure;

  @override
  String get id => 'writer';

  @override
  String get displayName => 'Writer';

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  }) async {
    this.content = content;
    this.query = query;
    if (failure != null) throw failure!;
    return 'A short answer.';
  }
}
