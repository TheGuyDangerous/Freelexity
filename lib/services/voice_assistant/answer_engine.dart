import '../../models/voice_assistant_models.dart';

class AnswerEngineNotConfiguredException implements Exception {
  const AnswerEngineNotConfiguredException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineNotConfiguredException: $message';
}

class AnswerEngineException implements Exception {
  const AnswerEngineException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineException: $message';
}

abstract interface class AnswerEngine {
  Future<List<AnswerSource>> search(String query);

  Future<String> summarize(String query, List<AnswerSource> sources);
}
