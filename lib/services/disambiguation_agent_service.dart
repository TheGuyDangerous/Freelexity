import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ambiguity_detection_model.dart';
import '../models/disambiguation_option_model.dart';
import 'disambiguation_options.dart';
import 'disambiguation_prompt.dart';
import 'named_person_options.dart';

class DisambiguationAgentService {
  final http.Client? _client;

  DisambiguationAgentService({this._client});

  Future<List<DisambiguationOption>> generateOptions(
    AmbiguityDetectionResult ambiguityResult,
    List<Map<String, dynamic>> searchResults,
  ) async {
    if (!ambiguityResult.isAmbiguous) return [];

    final query = ambiguityResult.originalQuery;
    if (isNamedPersonQuery(query)) {
      return _namedPersonOptions(query, searchResults);
    }

    final apiKey = await _loadApiKey();
    if (apiKey.isEmpty) return [];
    final context = describeSearchResults(searchResults, indent: 6);
    return askForOptions(
      client: _client,
      apiKey: apiKey,
      prompt: disambiguationPrompt(ambiguityResult.ambiguityType),
      query: query,
      searchContext: context,
    );
  }

  Future<List<DisambiguationOption>> _namedPersonOptions(
    String query,
    List<Map<String, dynamic>> searchResults,
  ) async {
    final known = knownPersonOptions();
    try {
      final apiKey = await _loadApiKey();
      if (apiKey.isEmpty) return known;
      final more = await askForOptions(
        client: _client,
        apiKey: apiKey,
        prompt: namedPersonPrompt,
        query: query,
        searchContext: describeSearchResults(searchResults, indent: 12),
      );
      return [...known, ...more.where(isNewPersonOption).take(3)];
    } catch (e) {
      debugPrint('Error generating additional options: $e');
      return known;
    }
  }

  Future<String> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('groqApiKey') ?? '';
  }
}
