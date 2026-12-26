import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ambiguity_detection_model.dart';
import '../utils/timeouts.dart';
import 'determiner_prompt.dart';
import 'determiner_reply.dart';
import 'groq_chat_request.dart';
import 'llm/chat_completion.dart';
import 'named_person_options.dart';

class DeterminerAgentService {
  static const double _defaultAmbiguityThreshold = 0.45;

  final http.Client? _client;

  DeterminerAgentService({this._client});

  Future<AmbiguityDetectionResult> detectAmbiguity(String query) async {
    if (query.trim().isEmpty) return notAmbiguous(query, 'none');
    if (isNamedPersonQuery(query)) {
      return AmbiguityDetectionResult(
        isAmbiguous: true,
        confidenceScore: 1.0,
        ambiguityType: 'named_entity',
        originalQuery: query,
      );
    }

    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool('enableAmbiguityDetection') ?? true)) {
      return notAmbiguous(query, 'disabled');
    }
    final apiKey = prefs.getString('groqApiKey') ?? '';
    if (apiKey.isEmpty) return notAmbiguous(query, 'api_key_missing');
    final threshold =
        prefs.getDouble('ambiguityThreshold') ?? _defaultAmbiguityThreshold;

    try {
      final response = await sendToGroq(
        groqChat(
          system: determinerPrompt,
          user: query,
          maxTokens: 100,
          temperature: 0.1,
        ),
        apiKey: apiKey,
        timeout: groqTimeout,
        client: _client,
      );
      if (response.statusCode != 200) {
        debugPrint('API call failed with status code: ${response.statusCode}');
        return notAmbiguous(query, 'api_error');
      }
      final reply = chatCompletionContent(jsonDecode(response.body));
      return readDeterminerReply(reply, query, threshold);
    } catch (e) {
      debugPrint('Error in ambiguity detection: $e');
      return notAmbiguous(query, 'service_error');
    }
  }
}
