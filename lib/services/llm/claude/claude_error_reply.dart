import 'dart:convert';

import '../../../utils/format/short_text.dart';
import 'claude_exception.dart';

ClaudeException claudeErrorReply(int status, String body) {
  final error = _errorIn(body);
  final details = error['details'];
  final code = details is Map ? details['error_code'] : null;
  if (code == 'enforced_spend_limit_reached') {
    return ClaudeException(ClaudeProblem.noCredit);
  }
  final problem = _problemOfType(error['type']) ?? _problemOfStatus(status);
  final message = error['message'];
  return ClaudeException(
    problem,
    details: message is String ? shortText(message) : '$status',
  );
}

Map<dynamic, dynamic> _errorIn(String body) {
  try {
    final data = jsonDecode(body);
    final error = data is Map ? data['error'] : null;
    return error is Map ? error : const {};
  } on FormatException {
    return const {};
  }
}

ClaudeProblem? _problemOfType(Object? type) => switch (type) {
  'authentication_error' => ClaudeProblem.wrongKey,
  'billing_error' => ClaudeProblem.noCredit,
  'not_found_error' => ClaudeProblem.modelMissing,
  'request_too_large' => ClaudeProblem.tooLarge,
  'rate_limit_error' => ClaudeProblem.rateLimited,
  'overloaded_error' || 'api_error' => ClaudeProblem.busy,
  'timeout_error' => ClaudeProblem.timeout,
  _ => null,
};

ClaudeProblem _problemOfStatus(int status) => switch (status) {
  401 => ClaudeProblem.wrongKey,
  402 => ClaudeProblem.noCredit,
  413 => ClaudeProblem.tooLarge,
  429 => ClaudeProblem.rateLimited,
  >= 500 => ClaudeProblem.busy,
  _ => ClaudeProblem.failed,
};
