import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/determiner_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/determiner_replies.dart';
import '../helpers/json_replies.dart';

void main() {
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test('posts the query to the Groq chat completions API', () async {
    await detect(
      'jaguar speed',
      chatReply(
        '{"isAmbiguous": false, "confidenceScore": 0.1, "ambiguityType": "none"}',
      ),
      requests,
    );

    expect(requests, hasLength(1));
    final request = requests.single;
    expect(request.method, 'POST');
    expect(
      request.url,
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
    );
    expect(request.headers['Authorization'], 'Bearer test-key');
    expect(request.headers['Content-Type'], startsWith('application/json'));

    final body = sentJson(request);
    expect(body['model'], 'llama-3.3-70b-versatile');
    expect(body['max_tokens'], 100);
    expect(body['temperature'], 0.1);
    final messages = sentMessages(body);
    expect(messages.first['role'], 'system');
    expect(messages.first['content'], contains('Ambiguity Determiner Agent'));
    expect(messages.last, {'role': 'user', 'content': 'jaguar speed'});
  });

  test('fills in defaults for fields the model leaves out', () async {
    final result = await detect('jaguar', chatReply('{}'));

    expect(result.isAmbiguous, isFalse);
    expect(result.confidenceScore, 0.0);
    expect(result.ambiguityType, 'none');
  });

  test('uses the default http client when none is injected', () async {
    final result = await http.runWithClient(
      () => DeterminerAgentService().detectAmbiguity('jaguar'),
      () => replyingClient(
        chatReply(
          '{"isAmbiguous": true, "confidenceScore": 0.9, "ambiguityType": "homonym"}',
        ),
        requests,
      ),
    );

    expect(
      requests.single.url,
      Uri.parse('https://api.groq.com/openai/v1/chat/completions'),
    );
    expect(requests.single.headers['Authorization'], 'Bearer test-key');
    expect(result.isAmbiguous, isTrue);
    expect(result.ambiguityType, 'homonym');
  });
}
