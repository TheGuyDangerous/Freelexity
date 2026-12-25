import '../../models/voice_assistant_models.dart';

/// Thrown when the search or summary backend has not been set up yet (for
/// example no API key in settings).
class AnswerEngineNotConfiguredException implements Exception {
  const AnswerEngineNotConfiguredException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineNotConfiguredException: $message';
}

/// Searches the web and summarises the results for the voice assistant.
abstract interface class AnswerEngine {
  /// Returns the pages to answer from (an empty list when nothing was found).
  Future<List<AnswerSource>> search(String query);

  Future<String> summarize(String query, List<AnswerSource> sources);
}
