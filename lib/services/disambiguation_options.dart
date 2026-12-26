import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../l10n/l10n.dart';
import '../models/disambiguation_option_model.dart';
import '../utils/timeouts.dart';
import 'disambiguation_prompt.dart';
import 'groq_chat_request.dart';
import 'llm/chat_completion.dart';

Future<List<DisambiguationOption>> askForOptions({
  required http.Client? client,
  required String apiKey,
  required String prompt,
  required String query,
  required String searchContext,
}) async {
  try {
    final response = await sendToGroq(
      groqChat(
        system: prompt,
        user: disambiguationQuestion(query, searchContext),
        maxTokens: 1000,
        temperature: 0.7,
      ),
      apiKey: apiKey,
      timeout: groqTimeout,
      client: client,
    );
    if (response.statusCode != 200) {
      debugPrint('API call failed with status code: ${response.statusCode}');
      return [];
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    return _readOptions(chatCompletionContent(data), query);
  } catch (e) {
    debugPrint('Error generating disambiguation options: $e');
    return [];
  }
}

List<DisambiguationOption> _readOptions(Object? reply, String query) {
  try {
    if (reply is! String) throw const FormatException('The reply has no text');
    final options = jsonDecode(reply.trim());
    if (options is List) {
      return options
          .map((option) => _readOption(option as Map<String, dynamic>, query))
          .toList();
    }
    debugPrint('Invalid response format: $options');
  } catch (e) {
    debugPrint('Error parsing disambiguation options: $e');
    debugPrint('Response was: $reply');
  }
  return [];
}

DisambiguationOption _readOption(Map<String, dynamic> option, String query) {
  return DisambiguationOption(
    id: const Uuid().v4(),
    displayText:
        option['displayText'] as String? ?? L10n.current.ambiguityUnknownOption,
    description: option['description'] as String? ?? '',
    context: option['context'] as String? ?? '',
    enhancedQuery: option['enhancedQuery'] as String? ?? query,
  );
}
