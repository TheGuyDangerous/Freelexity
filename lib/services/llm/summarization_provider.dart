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
      'You are a helpful Search Summarizer Assistant. Summarize the following content concisely, focusing on the user query. Don\'t include the user query in the summary, or act like you are an AI.';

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

  static String cleanReply(String reply) =>
      reply.replaceAll(_reasoning, '').trim();
}
