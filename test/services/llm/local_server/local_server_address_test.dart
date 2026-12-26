import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_address.dart';

void main() {
  String? normalize(String value) => tryLocalServerAddress(value)?.toString();

  test('adds http:// when the scheme is missing', () {
    expect(normalize('192.168.1.10:11434'), 'http://192.168.1.10:11434');
  });

  test('drops trailing slashes and OpenAI or Ollama API paths', () {
    expect(normalize('http://10.0.2.2:1234/v1/'), 'http://10.0.2.2:1234');
    expect(
      normalize('http://host:8080/v1/chat/completions'),
      'http://host:8080',
    );
    expect(normalize('http://host:11434/api/tags'), 'http://host:11434');
    expect(normalize('https://example.com/v1/models'), 'https://example.com');
  });

  test('keeps a reverse-proxy prefix', () {
    expect(normalize('https://box.lan/ollama/v1'), 'https://box.lan/ollama');
  });

  test('rejects empty and non-http addresses', () {
    expect(normalize(''), isNull);
    expect(normalize('   '), isNull);
    expect(normalize('ftp://host:21'), isNull);
  });
}
