import 'package:freelexity/services/llm/summarization_provider.dart';

class LocalModel implements SummarizationProvider {
  LocalModel(this.reply);

  final String reply;
  final List<String> users = [];

  @override
  String get id => 'server:test';

  @override
  String get displayName => 'Local server';

  @override
  Future<String> summarize({required String content, required String query}) =>
      throw UnimplementedError();

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) async {
    users.add(user);
    return reply;
  }
}
