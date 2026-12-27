import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException, TlsException;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'local_server_stream.dart';

class LocalServerApi {
  final Uri base;
  final String apiKey;
  final http.Client? _client;

  const LocalServerApi({
    required this.base,
    required this.apiKey,
    this._client,
  });

  Future<http.Response> get(String path, {required Duration timeout}) =>
      _send((client) => client.get(_url(path), headers: _headers), timeout);

  Future<http.Response> post(
    String path,
    Map<String, Object> body, {
    required Duration timeout,
    ValueChanged<String>? onText,
  }) => _send((client) async {
    final request = http.Request('POST', _url(path))
      ..headers.addAll(_headers)
      ..body = jsonEncode(body);
    return readServerStream(await client.send(request), onText);
  }, timeout);

  Uri _url(String path) => base.replace(path: '${base.path}$path');

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
  };

  Future<http.Response> _send(
    Future<http.Response> Function(http.Client client) request,
    Duration timeout,
  ) async {
    final client = _client ?? http.Client();
    final http.Response response;
    try {
      response = await request(client).timeout(timeout);
    } on TimeoutException {
      throw SummarizationException(
        L10n.current.localServerTimeout('$base', _describe(timeout)),
      );
    } on TlsException {
      throw SummarizationException(L10n.current.localServerTls('$base'));
    } on SocketException {
      throw _unreachable();
    } on http.ClientException {
      throw _unreachable();
    } on FormatException {
      throw SummarizationException(L10n.current.localServerUnreadable);
    } finally {
      if (_client == null) client.close();
    }
    final status = response.statusCode;
    if (status == 401 || status == 403) {
      throw SummarizationException(
        L10n.current.localServerRefused('$base', '$status'),
      );
    }
    return response;
  }

  SummarizationException _unreachable() =>
      SummarizationException(L10n.current.localServerUnreachable('$base'));

  String _describe(Duration duration) => duration.inSeconds >= 60
      ? L10n.current.durationMinutes(duration.inMinutes)
      : L10n.current.durationSeconds(duration.inSeconds);
}
