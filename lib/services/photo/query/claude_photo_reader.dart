import 'dart:convert';
import 'dart:typed_data';

import '../../llm/claude/claude_api.dart';
import '../../llm/claude/claude_exception.dart';
import 'image_query_errors.dart';
import 'image_query_request.dart';

Future<String> askClaudeAboutPhoto(
  ClaudeApi api,
  String model,
  Uint8List bytes,
  String mimeType,
) async {
  final photo = {
    'type': 'base64',
    'media_type': mimeType,
    'data': base64Encode(bytes),
  };
  try {
    final reply = await api.ask(
      model: model,
      content: [
        {'type': 'image', 'source': photo},
        {'type': 'text', 'text': imageQueryPrompt},
      ],
    );
    return reply.text;
  } on ClaudeException catch (e) {
    throw ImageQueryException(e.message);
  }
}
