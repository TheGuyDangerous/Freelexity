import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../summarization_provider.dart';
import 'claude_error_reply.dart';
import 'claude_exception.dart';

class ClaudeReply {
  final String text;
  final String model;
  final bool wasCutOff;

  const ClaudeReply({
    required this.text,
    required this.model,
    required this.wasCutOff,
  });
}

Future<ClaudeReply> readClaudeStream(
  Stream<String> lines, {
  ValueChanged<String>? onText,
}) async {
  final text = StringBuffer();
  var model = '';
  String? stopReason;

  await for (final line in lines) {
    if (!line.startsWith('data:')) continue;
    final data = line.substring(5);
    final event = jsonDecode(data) as Map<String, dynamic>;
    switch (event['type']) {
      case 'message_start':
        model = _part(event, 'message')['model'] as String? ?? model;
      case 'content_block_start':
        final block = _part(event, 'content_block');
        if (block['type'] != 'fallback') continue;
        model = _part(block, 'to')['model'] as String? ?? model;
      case 'content_block_delta':
        final delta = _part(event, 'delta');
        if (delta['type'] != 'text_delta') continue;
        text.write(delta['text']);
        onText?.call(text.toString());
      case 'message_delta':
        stopReason = _part(event, 'delta')['stop_reason'] as String?;
      case 'error':
        throw claudeErrorReply(200, data);
    }
  }
  return _finished(text.toString(), model, stopReason);
}

Map<String, dynamic> _part(Map<String, dynamic> event, String name) =>
    event[name] as Map<String, dynamic>? ?? const {};

ClaudeReply _finished(String text, String model, String? stopReason) {
  if (stopReason == null) throw ClaudeException(ClaudeProblem.offline);
  if (stopReason == 'refusal') throw ClaudeException(ClaudeProblem.refused);
  final reply = SummarizationPrompt.cleanReply(text);
  if (reply.isEmpty) throw ClaudeException(ClaudeProblem.empty);
  return ClaudeReply(
    text: reply,
    model: model,
    wasCutOff: stopReason != 'end_turn',
  );
}
