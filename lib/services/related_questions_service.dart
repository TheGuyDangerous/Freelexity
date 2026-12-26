import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/search_language.dart';
import 'llm/llm_settings.dart';
import 'llm/summarization_provider.dart';
import 'llm/summarizer.dart';

/// Suggests follow-up questions under an answer, with the summarization
/// provider picked in Settings: Groq, a local server or an on-device model.
///
/// Before, they always came from Groq, so they silently disappeared for a
/// user without a Groq key.
class RelatedQuestionsService {
  RelatedQuestionsService({
    LlmSettingsStore? settings,
    ProviderFactory? createProvider,
  }) : _settings = settings ?? LlmSettingsStore(),
       _createProvider = createProvider ?? Summarizer.providerFor;

  final LlmSettingsStore _settings;
  final ProviderFactory _createProvider;

  /// Questions shown at most.
  static const int maxQuestions = 4;

  static const String _instructions =
      'Generate 4 thoughtful and engaging follow-up questions based on the given query and summary.ONLY PROVIDE THE QUESTIONS, NO OTHER TEXT. Each question should:\n\n1. Be specific and detailed enough to provide clear context (10-15 words)\n2. Explore a different aspect of the topic to encourage deeper exploration\n3. Use natural, conversational language as if continuing a discussion\n4. Be phrased to elicit informative responses rather than just yes/no answers\n\nMake sure the questions feel like natural extensions of the original topic and would be interesting for the user to explore further.';

  /// The system prompt, asking for the questions in the app's language.
  static String get systemPrompt =>
      '$_instructions ${SummarizationPrompt.languageInstruction(SearchLanguage.code())}';

  /// Up to [maxQuestions] questions about [query] and its [summary], or an
  /// empty list when there are none (no Groq key for Groq, a provider that
  /// fails). Never throws: the questions are an extra.
  Future<List<String>> generate({
    required String query,
    required String summary,
  }) async {
    try {
      final settings = await _settings.load();
      if (settings.requiresGroqKey) {
        final prefs = await SharedPreferences.getInstance();
        if ((prefs.getString('groqApiKey') ?? '').isEmpty) return const [];
      }
      final provider = await _createProvider(settings);
      final reply = await provider.complete(
        system: systemPrompt,
        user:
            'Query: $query\n\nSummary: $summary\n\nGenerate 4 thoughtful, '
            'diverse follow-up questions that would naturally continue this '
            'conversation:',
        // A phone CPU writes a few tokens a second, and the model is busy
        // for the next question meanwhile.
        maxTokens: settings.provider == SummarizationProviderType.onDevice
            ? 160
            : 350,
        temperature: 0.7,
      );
      return parseQuestions(reply);
    } catch (e) {
      debugPrint('Could not get related questions: $e');
      return const [];
    }
  }

  static final _numbering = RegExp(r'^\s*(?:\d+[.)]|[-*•])\s*');

  /// The questions in a model's reply: one per line, without numbering,
  /// bullets, bold markers or reasoning.
  static List<String> parseQuestions(String reply) =>
      SummarizationPrompt.cleanReply(reply)
          .split('\n')
          .map(
            (line) =>
                line.replaceFirst(_numbering, '').replaceAll('**', '').trim(),
          )
          .where((line) => line.isNotEmpty)
          .take(maxQuestions)
          .toList();
}
