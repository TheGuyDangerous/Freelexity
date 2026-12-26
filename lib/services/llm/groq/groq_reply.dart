import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import '../../../utils/format/short_text.dart';
import '../summarization_provider.dart';

String readGroqReply(http.Response response) {
  switch (response.statusCode) {
    case 200:
      return _readText(response.body);
    case 401:
      throw SummarizationException(L10n.current.groqInvalidKey);
    case 429:
      throw SummarizationException(L10n.current.groqRateLimited);
    default:
      throw SummarizationException(
        L10n.current.groqFailed(
          '${response.statusCode}',
          shortText(response.body),
        ),
      );
  }
}

String _readText(String body) {
  final String? text;
  try {
    final data = jsonDecode(body) as Map<String, dynamic>;
    final choices = data['choices'] as List<dynamic>;
    final choice = choices.first as Map<String, dynamic>;
    final message = choice['message'] as Map<String, dynamic>;
    text = message['content'] as String?;
  } catch (_) {
    throw SummarizationException(L10n.current.groqUnreadable);
  }
  if (text == null || text.trim().isEmpty) {
    throw SummarizationException(L10n.current.groqEmptySummary);
  }
  return text;
}
