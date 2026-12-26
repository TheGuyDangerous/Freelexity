import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:http/testing.dart';

import '../../../helpers/llm/local_server_with.dart';

void main() {
  test('reports a TLS failure instead of throwing', () async {
    final result = await LocalServerProvider(
      endpoint: 'https://host:11434',
      model: '',
      client: MockClient(
        (_) async => throw const HandshakeException('handshake failed'),
      ),
    ).testConnection();

    expect(result.success, isFalse);
    expect(result.message, contains('try http://'));
  });

  test('reports an unexpected error instead of throwing', () async {
    final result = await LocalServerProvider(
      endpoint: 'http://host:11434',
      model: '',
      client: MockClient((_) async => throw StateError('client closed')),
    ).testConnection();

    expect(result.success, isFalse);
    expect(result.message, contains('client closed'));
  });

  test('reports failures instead of throwing', () async {
    final result = await LocalServerProvider(
      endpoint: '',
      model: '',
      client: serverWith(['a']),
    ).testConnection();

    expect(result.success, isFalse);
    expect(result.message, contains('Enter the local server address'));
  });
}
