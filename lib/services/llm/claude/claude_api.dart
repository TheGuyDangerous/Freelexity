import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'claude_error_reply.dart';
import 'claude_exception.dart';
import 'claude_key.dart';
import 'claude_key_store.dart';
import 'claude_models.dart';
import 'claude_reply.dart';
import 'claude_request.dart';

class ClaudeApi {
  final http.Client? _client;
  final ClaudeKeyStore _keyStore;
  final Duration timeout;

  const ClaudeApi({
    this._client,
    this._keyStore = const ClaudeKeyStore(),
    this.timeout = const Duration(seconds: 60),
  });

  Future<ClaudeReply> ask({
    required String model,
    required Object content,
    String? system,
    ValueChanged<String>? onText,
  }) async {
    final key = await _keyStore.read();
    if (key.isEmpty) throw ClaudeException(ClaudeProblem.noKey);
    final request = claudeMessageRequest(
      key: key,
      model: model,
      content: content,
      system: system,
    );
    try {
      return await _send(
        request,
        (lines) => readClaudeStream(lines, onText: onText),
      );
    } on ClaudeException catch (e) {
      final isLimited = e.problem == ClaudeProblem.rateLimited;
      if (!isLimited || !isClaudeAccessToken(key)) rethrow;
      throw ClaudeException(ClaudeProblem.tokenLimited);
    }
  }

  Future<List<String>> listModels(String key) => _send(
    claudeModelsRequest(key),
    (lines) async => readClaudeModels(await lines.join('\n')),
  );

  Future<T> _send<T>(
    http.Request request,
    Future<T> Function(Stream<String> lines) read,
  ) async {
    final client = _client ?? http.Client();
    try {
      final response = await client.send(request).timeout(timeout);
      final text = response.stream.transform(utf8.decoder);
      if (response.statusCode != 200) {
        throw claudeErrorReply(response.statusCode, await text.join());
      }
      final lines = text.transform(const LineSplitter());
      return await read(lines).timeout(timeout * 2);
    } on TimeoutException {
      throw ClaudeException(ClaudeProblem.timeout);
    } on IOException {
      throw ClaudeException(ClaudeProblem.offline);
    } on http.ClientException {
      throw ClaudeException(ClaudeProblem.offline);
    } on FormatException {
      throw ClaudeException(ClaudeProblem.offline);
    } finally {
      if (_client == null) client.close();
    }
  }
}
