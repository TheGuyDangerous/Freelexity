import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import '../../../utils/format/short_text.dart';
import '../summarization_provider.dart';

String readServerReply(
  http.Response response, {
  required Uri base,
  required String model,
}) {
  final status = response.statusCode;
  if (status == 404) {
    throw SummarizationException(
      L10n.current.localServerCouldNotRun('$base', model, _errorText(response)),
    );
  }
  if (status != 200) {
    throw SummarizationException(
      L10n.current.localServerFailed('$status', _errorText(response)),
    );
  }

  final text = _readText(response.body);
  if (text == null) {
    throw SummarizationException(L10n.current.localServerUnreadable);
  }
  final reply = SummarizationPrompt.cleanReply(text);
  if (reply.isEmpty) {
    throw SummarizationException(L10n.current.localServerEmptySummary);
  }
  return reply;
}

String? _readText(String body) {
  try {
    final data = jsonDecode(body);
    if (data is! Map<String, dynamic>) return null;
    final choices = data['choices'];
    if (choices is! List || choices.isEmpty) return null;
    final first = choices.first;
    if (first is! Map) return null;
    final message = first['message'];
    if (message is! Map) return null;
    final text = message['content'];
    return text is String ? text : null;
  } on FormatException {
    return null;
  }
}

String _errorText(http.Response response) {
  final text = response.body.trim();
  if (text.isEmpty) return L10n.current.localServerNoDetails;
  return _errorInJson(response.body) ?? shortText(text);
}

String? _errorInJson(String body) {
  try {
    final data = jsonDecode(body);
    final error = data is Map ? data['error'] : null;
    if (error is String) return error;
    final message = error is Map ? error['message'] : null;
    return message is String ? message : null;
  } on FormatException {
    return null;
  }
}
