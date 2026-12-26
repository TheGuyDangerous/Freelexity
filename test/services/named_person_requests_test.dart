import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/disambiguation_cases.dart';
import '../helpers/json_replies.dart';

const query = 'trapti sharma';

void main() {
  late List<http.Request> requests;

  setUp(() {
    requests = [];
    SharedPreferences.setMockInitialValues({'groqApiKey': 'test-key'});
  });

  test(
    'adds up to three new profiles from the API, skipping duplicates',
    () async {
      final options = await optionsFor(
        query,
        optionsReply([
          {'displayText': 'Trapti Sharma - Professor at VIT'},
          {'displayText': 'Trapti Sharma - LinkedIn Profile'},
          {
            'displayText': 'Trapti Sharma - Cardiologist',
            'enhancedQuery': 'Trapti Sharma cardiologist',
          },
          {'displayText': 'Trapti Sharma - Journalist'},
          {'displayText': 'Trapti Sharma - Architect'},
          {'displayText': 'Trapti Sharma - One too many'},
        ]),
        requests,
      );

      expect(options.map((o) => o.displayText), [
        'Dr. Trapti Sharma - VIT Bhopal (PHD)',
        'Trapti Sharma - Senior System Engineer',
        'Trapti Sharma - Cardiologist',
        'Trapti Sharma - Journalist',
        'Trapti Sharma - Architect',
      ]);
      expect(options[2].enhancedQuery, 'Trapti Sharma cardiologist');
      expect(options[3].enhancedQuery, query);

      final messages = sentMessages(sentJson(requests.single));
      expect(
        messages.first['content'],
        contains('a person named "Trapti Sharma"'),
      );
      expect(messages.last['content'], contains('Title: Jaguar Cars'));
    },
  );

  test(
    'decodes extra profiles as UTF-8 when the server names no charset',
    () async {
      final options = await optionsFor(
        query,
        chatReplyWithoutCharset(
          jsonEncode([
            {'displayText': 'Trapti Sharma – Café owner'},
          ]),
        ),
      );

      expect(options.last.displayText, 'Trapti Sharma – Café owner');
    },
  );

  test(
    'asks the default http client for extra profiles when none is injected',
    () async {
      final options = await http.runWithClient(
        () => DisambiguationAgentService().generateOptions(
          ambiguous(query),
          searchResults,
        ),
        () => replyingClient(
          optionsReply([
            {'displayText': 'Trapti Sharma - Architect'},
          ]),
          requests,
        ),
      );

      expect(requests, hasLength(1));
      expect(
        options.map((o) => o.displayText),
        contains('Trapti Sharma - Architect'),
      );
    },
  );
}
