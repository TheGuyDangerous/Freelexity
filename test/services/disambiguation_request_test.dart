import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/disambiguation_cases.dart';
import '../helpers/json_replies.dart';

void main() {
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  DisambiguationAgentService serviceReplying(http.Response reply) =>
      DisambiguationAgentService(client: replyingClient(reply, requests));

  test(
    'sends the query, its ambiguity type and the top three results',
    () async {
      final service = serviceReplying(chatReply('[]'));

      await service.generateOptions(
        ambiguous('jaguar', type: 'homonym'),
        searchResults,
      );

      expect(requests, hasLength(1));
      final request = requests.single;
      expect(request.method, 'POST');
      expect(
        request.url,
        Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
      );
      expect(request.headers['Authorization'], 'Bearer test-key');

      final body = sentJson(request);
      expect(body['model'], 'llama-3.3-70b-versatile');
      expect(body['max_tokens'], 1000);
      expect(body['temperature'], 0.7);
      final messages = sentMessages(body);
      expect(
        messages.first['content'],
        contains('ambiguous query of type: "homonym"'),
      );
      final userMessage = messages.last['content'] as String;
      expect(userMessage, contains('Query: jaguar'));
      expect(userMessage, contains('Title: Jaguar - Wikipedia'));
      expect(userMessage, contains('Description: Luxury cars'));
      expect(userMessage, contains('URL: https://www.jaguars.com'));
      expect(userMessage, isNot(contains('Fourth result')));
    },
  );

  test('uses the default http client when none is injected', () async {
    final options = await http.runWithClient(
      () => DisambiguationAgentService().generateOptions(
        ambiguous('jaguar'),
        searchResults,
      ),
      () => replyingClient(
        optionsReply([
          {'displayText': 'Jaguar Cars', 'enhancedQuery': 'Jaguar car brand'},
        ]),
        requests,
      ),
    );

    expect(
      requests.single.url,
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
    );
    expect(options.single.displayText, 'Jaguar Cars');
  });
}
