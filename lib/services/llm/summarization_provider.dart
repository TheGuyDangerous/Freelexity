import '../../utils/search_language.dart';

/// Turns the scraped text of the top search results into a short answer.
///
/// Implementations: `GroqProvider` (cloud, needs a Groq key),
/// `LocalServerProvider` (an OpenAI-compatible server such as Ollama,
/// LM Studio or llama.cpp's server) and `OnDeviceProvider` (a GGUF model
/// running in the app through llama.cpp).
abstract interface class SummarizationProvider {
  /// Identifies the provider and the model it uses, for example
  /// `groq:llama-3.3-70b-versatile`. Summaries are cached per id, so two
  /// providers that could answer differently must not share one.
  String get id;

  /// A short name for messages, such as "Groq" or "Local server".
  String get displayName;

  /// Summarizes [content] with the user's [query] in mind.
  ///
  /// Throws a [SummarizationException] with a message that can be shown to
  /// the user when the summary cannot be produced.
  Future<String> summarize({required String content, required String query});

  /// The model's reply to [user] under the instructions in [system], for
  /// the app's other uses of the model, such as the follow-up questions.
  ///
  /// Throws a [SummarizationException] like [summarize].
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  });
}

/// A summarization failure whose [message] is written for the user.
class SummarizationException implements Exception {
  const SummarizationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The prompt every provider sends, so summaries read the same whichever
/// model writes them.
class SummarizationPrompt {
  const SummarizationPrompt._();

  static const String _instructions =
      'You are a helpful Search Summarizer Assistant. Summarize the following content concisely, focusing on the user query. Don\'t include the user query in the summary, or act like you are an AI.';

  /// The system prompt, asking for the summary in the language the app is
  /// shown in: pages are often in English while the user reads the app in
  /// Spanish, French or Hindi.
  static String get system => systemFor(SearchLanguage.code());

  /// The system prompt asking for an answer in [languageCode].
  static String systemFor(String languageCode) =>
      '$_instructions ${languageInstruction(languageCode)}';

  /// "Write your answer in Spanish.", for prompts of other features too.
  static String languageInstruction(String languageCode) =>
      'Write your answer in ${languageName(languageCode)}.';

  /// The English name of [languageCode], as models understand it best.
  static String languageName(String languageCode) =>
      switch (languageCode.toLowerCase()) {
        'es' => 'Spanish',
        'fr' => 'French',
        'hi' => 'Hindi',
        _ => 'English',
      };

  /// Builds the user message. Content longer than [maxContentChars] is cut,
  /// which keeps small local models inside their context window.
  static String user({
    required String query,
    required String content,
    int? maxContentChars,
  }) {
    var text = content;
    if (maxContentChars != null && text.length > maxContentChars) {
      text = text.substring(0, maxContentChars);
    }
    return 'Query: $query\nContent: $text';
  }

  static final RegExp _reasoning = RegExp(
    r'<think>.*?</think>',
    dotAll: true,
    caseSensitive: false,
  );

  /// Removes the `<think>...</think>` reasoning that some local models
  /// (Qwen3, DeepSeek-R1 and others) put before their answer.
  static String cleanReply(String reply) =>
      reply.replaceAll(_reasoning, '').trim();
}
