import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';
import 'package:freelexity/services/llm/prompt/large_model_prompt.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/app/failures.dart';
import '../../../helpers/search/json_replies.dart';

void main() {
  test('fails without a Groq key and sends nothing', () async {
    SharedPreferences.setMockInitialValues({});
    var calls = 0;
    final service = GroqApiService(
      client: MockClient((_) async {
        calls++;
        return chatReply('unused');
      }),
    );

    await expectLater(
      service.summarizeContent('content', 'query'),
      failsWith(contains('Groq API key is not set')),
    );
    expect(calls, 0);
  });

  test('posts the summarizer prompt and returns the reply', () async {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
    late http.Request sent;
    final service = GroqApiService(
      client: MockClient((request) async {
        sent = request;
        return chatReply('A short summary.');
      }),
    );

    final summary = await service.summarizeContent(
      'Scraped page text',
      'what is dart',
    );

    expect(summary, 'A short summary.');
    expect(sent.method, 'POST');
    expect(
      sent.url.toString(),
      'https://api.groq.com/openai/v1/chat/completions',
    );
    expect(sent.headers['Authorization'], 'Bearer test-key');
    final body = sentJson(sent);
    expect(body['model'], GroqApiService.model);
    expect(body['max_tokens'], 1500);
    expect(body['temperature'], 0.2);
    final messages = sentMessages(body);
    expect(messages.first['role'], 'system');
    final prompt = largeModelPrompt(
      question: 'what is dart',
      content: 'Scraped page text',
    );
    expect(messages.first['content'], prompt.system);
    expect(messages.last['content'], prompt.user);
  });

  test('chat sends any prompt with its own limits', () async {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
    late http.Request sent;
    final service = GroqApiService(
      client: MockClient((request) async {
        sent = request;
        return chatReply('1. Why?');
      }),
    );

    final reply = await service.chat(
      system: 'Suggest questions.',
      user: 'Query: q',
      maxTokens: 350,
      temperature: 0.7,
    );

    expect(reply, '1. Why?');
    final body = sentJson(sent);
    expect(body['model'], GroqApiService.model);
    expect(body['max_tokens'], 350);
    expect(body['temperature'], 0.7);
    expect((body['messages'] as List<dynamic>).first, {
      'role': 'system',
      'content': 'Suggest questions.',
    });
  });
}
