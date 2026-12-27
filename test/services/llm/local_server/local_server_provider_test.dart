import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/local_server/local_server_provider.dart';
import 'package:freelexity/services/llm/prompt/large_model_prompt.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../helpers/search/json_replies.dart';

void main() {
  test('posts an OpenAI chat completion and returns the reply', () async {
    late http.Request sent;
    final provider = LocalServerProvider(
      endpoint: 'http://192.168.1.5:11434/',
      model: 'llama3.2:1b',
      client: MockClient((request) async {
        sent = request;
        return chatReply('Local summary.');
      }),
    );

    final summary = await provider.summarize(content: 'page', query: 'q');

    expect(summary, 'Local summary.');
    expect(sent.method, 'POST');
    expect(sent.url.toString(), 'http://192.168.1.5:11434/v1/chat/completions');
    expect(sent.headers.containsKey('Authorization'), isFalse);
    final body = sentJson(sent);
    expect(body['model'], 'llama3.2:1b');
    expect(body['stream'], isFalse);
    final messages = sentMessages(body);
    final prompt = largeModelPrompt(question: 'q', content: 'page');
    expect(messages.first['content'], prompt.system);
    expect(messages.last['content'], prompt.user);
  });

  test('complete sends any prompt with its own limits', () async {
    late http.Request sent;
    final provider = LocalServerProvider(
      endpoint: 'http://192.168.1.5:11434',
      model: 'llama3.2:1b',
      client: MockClient((request) async {
        sent = request;
        return chatReply('<think>hm</think>1. Why?\n2. How?');
      }),
    );

    final reply = await provider.complete(
      system: 'Suggest questions.',
      user: 'Query: q',
      maxTokens: 120,
    );

    expect(reply, '1. Why?\n2. How?');
    final body = sentJson(sent);
    expect(body['max_tokens'], 120);
    expect(body['temperature'], 0.7);
    expect(body['messages'], [
      {'role': 'system', 'content': 'Suggest questions.'},
      {'role': 'user', 'content': 'Query: q'},
    ]);
  });

  test('drops <think> reasoning from the reply', () async {
    final provider = LocalServerProvider(
      endpoint: 'http://host:1234',
      model: 'qwen3',
      client: MockClient(
        (_) async => chatReply('<think>\nLet me see.\n</think>\n\nThe answer.'),
      ),
    );

    expect(await provider.summarize(content: 'c', query: 'q'), 'The answer.');
  });

  test('id separates servers and models for the summary cache', () {
    final a = LocalServerProvider(endpoint: 'host:1234/v1', model: 'a');
    final b = LocalServerProvider(endpoint: 'http://host:1234', model: 'b');

    expect(a.id, 'server:http://host:1234:a');
    expect(b.id, 'server:http://host:1234:b');
    expect(a.displayName, 'a');
  });
}
