import '../../models/answer_source.dart';
import '../search/search_provider.dart';

class AnswerEngineNotConfiguredException implements Exception {
  const AnswerEngineNotConfiguredException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineNotConfiguredException: $message';
}

class AnswerEngineCheckException implements Exception {
  const AnswerEngineCheckException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineCheckException: $message';
}

class AnswerEngineException implements Exception {
  const AnswerEngineException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineException: $message';
}

abstract interface class AnswerEngine {
  Future<List<AnswerSource>> search(
    String query, {
    IsCancelled isCancelled = neverCancelled,
  });

  Future<String> summarize(String query, List<AnswerSource> sources);
}
