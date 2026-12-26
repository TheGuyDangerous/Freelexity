import 'dart:convert';

import '../../llm/chat_completion.dart';

const int maxImageQueryLength = 120;

String imageQueryAnswer(String responseBody) {
  try {
    final content = chatCompletionContent(jsonDecode(responseBody));
    return content is String ? content : '';
  } on Object {
    return '';
  }
}

String cleanImageQuery(String answer) {
  final query = answer
      .replaceAll(RegExp(r'<think>[\s\S]*?</think>'), '')
      .split('\n')
      .map((line) => line.trim())
      .firstWhere((line) => line.isNotEmpty, orElse: () => '')
      .replaceFirst(
        RegExp(r'^(search\s+)?query\s*:\s*', caseSensitive: false),
        '',
      )
      .replaceAll(RegExp(r'''^["'`*\s]+|["'`*\s]+$'''), '')
      .replaceFirst(RegExp(r'\.$'), '')
      .trim();
  if (query.length <= maxImageQueryLength) return query;

  final cut = query.substring(0, maxImageQueryLength);
  final lastSpace = cut.lastIndexOf(' ');
  return (lastSpace > 0 ? cut.substring(0, lastSpace) : cut).trim();
}
