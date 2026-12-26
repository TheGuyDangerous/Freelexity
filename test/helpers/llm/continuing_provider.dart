import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

class ContinuingProvider extends Fake implements SummarizationProvider {
  final List<String> written = [];

  @override
  String get id => 'test';

  @override
  String get displayName => 'Test';

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  }) async {
    this.written.add(written);
    final text = written.isEmpty ? 'One.' : 'Two. Three.';
    onText?.call(text);
    return written.isEmpty ? '$text …' : text;
  }
}
