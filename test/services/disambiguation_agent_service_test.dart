import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/ambiguity_detection_model.dart';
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
    'returns nothing for an unambiguous query without calling the API',
    () async {
      final service = serviceReplying(chatReply('[]'));

      final options = await service.generateOptions(
        const AmbiguityDetectionResult(
          isAmbiguous: false,
          confidenceScore: 0.1,
          ambiguityType: 'none',
          originalQuery: 'jaguar',
        ),
        searchResults,
      );

      expect(options, isEmpty);
      expect(requests, isEmpty);
    },
  );

  test('returns nothing when there is no Groq key', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await optionsFor('jaguar', chatReply('[]'), requests), isEmpty);
    expect(requests, isEmpty);
  });

  test('turns the model\'s JSON list into options', () async {
    final options = await optionsFor(
      'jaguar',
      chatReply('''
        [
          {"displayText": "Jaguar (animal)", "description": "The big cat",
           "context": "wildlife", "enhancedQuery": "jaguar animal"},
          {"displayText": "Jaguar Cars", "description": "The car maker",
           "context": "automotive", "enhancedQuery": "Jaguar car brand"}
        ]
      '''),
    );

    expect(options.map((o) => o.displayText), [
      'Jaguar (animal)',
      'Jaguar Cars',
    ]);
    expect(options.first.description, 'The big cat');
    expect(options.first.context, 'wildlife');
    expect(options.last.enhancedQuery, 'Jaguar car brand');
    expect(options.first.id, isNot(options.last.id));
    expect(options.first.id, isNotEmpty);
  });

  test('fills in defaults for fields the model leaves out', () async {
    final options = await optionsFor('jaguar', chatReply('[{}]'));

    expect(options, hasLength(1));
    expect(options.single.displayText, 'Unknown option');
    expect(options.single.description, '');
    expect(options.single.context, '');
    expect(options.single.enhancedQuery, 'jaguar');
  });
}
