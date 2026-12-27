import 'package:flutter/foundation.dart';

import '../../utils/search_language.dart';

abstract interface class SummarizationProvider {
  String get id;

  String get displayName;

  Future<String> summarize({
    required String content,
    required String query,
    ValueChanged<String>? onText,
  });

  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  });
}

class SummarizationException implements Exception {
  const SummarizationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SummarizationPrompt {
  const SummarizationPrompt._();

  static const String _instructions =
      'You answer questions from numbered search results. Use only what the '
      'results say. Start with the answer and keep it short. After each '
      'sentence write the number of the result it comes from, like [2]. If '
      'the results do not answer the question, say so.';

  static String get system => systemFor(SearchLanguage.code());

  static String systemFor(String languageCode) =>
      '$_instructions ${languageInstruction(languageCode)}';

  static String languageInstruction(String languageCode) =>
      'Write your answer in ${languageName(languageCode)}.';

  static String languageName(String languageCode) =>
      switch (languageCode.toLowerCase()) {
        'es' => 'Spanish',
        'fr' => 'French',
        'hi' => 'Hindi',
        _ => 'English',
      };

  static String user({required String query, required String content}) =>
      'Query: $query\nContent: $content';

  static final RegExp _reasoning = RegExp(
    r'<think>.*?(</think>|$)',
    dotAll: true,
    caseSensitive: false,
  );

  static String cleanReply(String reply) =>
      reply.replaceAll(_reasoning, '').trim();
}
