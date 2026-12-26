import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/search_language.dart';
import 'llm_settings.dart';
import 'summarization_provider.dart';
import 'provider_for.dart';
import 'summarizer.dart';

class RelatedQuestionsService {
  RelatedQuestionsService({
    LlmSettingsStore? settings,
    ProviderFactory? createProvider,
  }) : _settings = settings ?? LlmSettingsStore(),
       _createProvider = createProvider ?? providerFor;

  final LlmSettingsStore _settings;
  final ProviderFactory _createProvider;

  static const int maxQuestions = 4;

  static const String _instructions =
      'Generate 4 thoughtful and engaging follow-up questions based on the given query and summary.ONLY PROVIDE THE QUESTIONS, NO OTHER TEXT. Each question should:\n\n1. Be specific and detailed enough to provide clear context (10-15 words)\n2. Explore a different aspect of the topic to encourage deeper exploration\n3. Use natural, conversational language as if continuing a discussion\n4. Be phrased to elicit informative responses rather than just yes/no answers\n\nMake sure the questions feel like natural extensions of the original topic and would be interesting for the user to explore further.';

  static String get systemPrompt =>
      '$_instructions ${SummarizationPrompt.languageInstruction(SearchLanguage.code())}';

  Future<List<String>> generate({
    required String query,
    required String summary,
    ValueChanged<List<String>>? onFound,
  }) async {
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
      maxTokens: settings.provider == SummarizationProviderType.onDevice
          ? 160
          : 350,
      temperature: 0.7,
      onText: (text) => onFound?.call(parseQuestions(_wholeLines(text))),
    );
    return parseQuestions(reply);
  }

  static String _wholeLines(String text) {
    final isThinking = text.contains('<think>') && !text.contains('</think>');
    final end = text.lastIndexOf('\n');
    return isThinking || end < 0 ? '' : text.substring(0, end);
  }

  static final _numbering = RegExp(r'^\s*(?:\d+[.)]|[-*•])\s*');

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
