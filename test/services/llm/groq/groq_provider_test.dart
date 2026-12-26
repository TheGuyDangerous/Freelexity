import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/groq/groq_api_service.dart';
import 'package:freelexity/services/llm/groq/groq_provider.dart';
import 'package:freelexity/services/llm/summarization_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('is a SummarizationProvider keyed by the Groq model', () {
    final SummarizationProvider provider = GroqProvider();

    expect(provider.id, 'groq:${GroqApiService.model}');
    expect(provider.displayName, 'Llama 3.3 70B');
  });

  test('summarizes through the Groq API with the stored key', () async {
    SharedPreferences.setMockInitialValues({'groqApiKey': 'key'});
    String? userMessage;
    final provider = GroqProvider(
      api: GroqApiService(
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final messages = body['messages'] as List<dynamic>;
          userMessage =
              (messages.last as Map<String, dynamic>)['content'] as String;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': 'Groq summary'},
                },
              ],
            }),
            200,
          );
        }),
      ),
    );

    final summary = await provider.summarize(content: 'page', query: 'q');

    expect(summary, 'Groq summary');
    expect(userMessage, 'Query: q\nContent: page');
  });
}
