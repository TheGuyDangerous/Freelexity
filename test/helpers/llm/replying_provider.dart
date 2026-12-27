import 'package:flutter/foundation.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';

class ReplyingProvider implements SummarizationProvider {
  final Object reply;
  String? system;
  String? user;
  int? maxTokens;

  ReplyingProvider(this.reply);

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
  }) => throw UnimplementedError();

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  }) async {
    this.system = system;
    this.user = user;
    this.maxTokens = maxTokens;
    if (reply is Exception) throw reply;
    final text = reply as String;
    for (final (index, _) in text.split(' ').indexed) {
      onText?.call(text.split(' ').take(index + 1).join(' '));
    }
    return text;
  }
}
