import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../chat_completion.dart';

Future<http.Response> readServerStream(
  http.StreamedResponse response,
  ValueChanged<String>? onText,
) async {
  final type = response.headers['content-type'] ?? '';
  if (response.statusCode != 200 || !type.contains('event-stream')) {
    return http.Response.fromStream(response);
  }
  final text = StringBuffer();
  var isCutOff = false;
  final lines = response.stream
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  await for (final line in lines) {
    if (!line.startsWith('data:')) continue;
    final data = line.substring(5).trim();
    if (data == '[DONE]') break;
    final event = jsonDecode(data) as Map<String, dynamic>;
    if (event['error'] != null) return _response(500, event);
    isCutOff = isCutOff || isCutOffCompletion(event);
    final piece = _pieceOf(event);
    if (piece.isEmpty) continue;
    text.write(piece);
    onText?.call('$text');
  }
  return _response(200, {
    'choices': [
      {
        'message': {'content': '$text'},
        if (isCutOff) 'finish_reason': 'length',
      },
    ],
  });
}

String _pieceOf(Map<String, dynamic> event) {
  final choices = event['choices'];
  if (choices is! List || choices.isEmpty) return '';
  final first = choices.first;
  final delta = first is Map ? first['delta'] : null;
  final piece = delta is Map ? delta['content'] : null;
  return piece is String ? piece : '';
}

http.Response _response(int status, Map<String, dynamic> body) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
