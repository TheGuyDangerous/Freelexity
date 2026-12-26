import '../../models/voice_assistant_models.dart';

/// Thrown when the search or summary backend has not been set up yet (for
/// example no API key in settings).
class AnswerEngineNotConfiguredException implements Exception {
  const AnswerEngineNotConfiguredException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineNotConfiguredException: $message';
}

/// The search or the summary failed. [message] says why in the app's
/// language (the search provider's or the summarizer's own explanation, such
/// as a rejected API key, a rate limit or no connection), so the overlay can
/// show it as is.
class AnswerEngineException implements Exception {
  const AnswerEngineException(this.message);

  final String message;

  @override
  String toString() => 'AnswerEngineException: $message';
}

/// Searches the web and summarises the results for the voice assistant.
abstract interface class AnswerEngine {
  /// Returns the pages to answer from (an empty list when nothing was found).
  ///
  /// Throws [AnswerEngineNotConfiguredException] before searching when a
  /// key is missing and [AnswerEngineException] when the search fails.
  Future<List<AnswerSource>> search(String query);

  /// Throws [AnswerEngineException] when the summary cannot be written.
  Future<String> summarize(String query, List<AnswerSource> sources);
}
