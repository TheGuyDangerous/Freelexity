import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';

import '../../../helpers/llm/local_server_with.dart';

void main() {
  test('succeeds and lists the models', () async {
    final result = await LocalServerProvider(
      endpoint: 'http://host:1234',
      model: 'a',
      client: serverWith(['a', 'b']),
    ).testConnection();

    expect(result.success, isTrue);
    expect(result.models, ['a', 'b']);
    expect(result.message, contains('2 models available'));
  });

  test('accepts an Ollama model named without its :latest tag', () async {
    final result = await LocalServerProvider(
      endpoint: 'http://host:11434',
      model: 'llama3.2',
      client: serverWith(['llama3.2:latest', 'phi3:mini']),
    ).testConnection();

    expect(result.success, isTrue);
  });

  test('an untagged name does not match other tags', () async {
    final result = await LocalServerProvider(
      endpoint: 'http://host:11434',
      model: 'llama3.2',
      client: serverWith(['llama3.2:1b']),
    ).testConnection();

    expect(result.success, isFalse);
    expect(result.message, contains('no model named "llama3.2"'));
  });

  test('flags a configured model the server does not have', () async {
    final result = await LocalServerProvider(
      endpoint: 'http://host:1234',
      model: 'missing',
      client: serverWith(['a']),
    ).testConnection();

    expect(result.success, isFalse);
    expect(result.models, ['a']);
    expect(result.message, contains('no model named "missing"'));
  });
}
