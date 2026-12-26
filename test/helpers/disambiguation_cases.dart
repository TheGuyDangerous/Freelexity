import 'dart:convert';

import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/models/disambiguation_option_model.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:http/http.dart' as http;

import 'json_replies.dart';

http.Response optionsReply(List<Object> options) =>
    chatReply(jsonEncode(options));

Future<List<DisambiguationOption>> optionsFor(
  String query,
  http.Response reply, [
  List<http.Request>? requests,
]) =>
    DisambiguationAgentService(client: replyingClient(reply, requests))
        .generateOptions(ambiguous(query), searchResults);

AmbiguityDetectionResult ambiguous(
  String query, {
  String type = 'named_entity',
}) {
  return AmbiguityDetectionResult(
    isAmbiguous: true,
    confidenceScore: 0.9,
    ambiguityType: type,
    originalQuery: query,
  );
}

const searchResults = [
  {
    'title': 'Jaguar - Wikipedia',
    'description': 'The big cat',
    'url': 'https://en.wikipedia.org/wiki/Jaguar',
  },
  {
    'title': 'Jaguar Cars',
    'description': 'Luxury cars',
    'url': 'https://www.jaguar.com',
  },
  {
    'title': 'Jacksonville Jaguars',
    'description': 'NFL team',
    'url': 'https://www.jaguars.com',
  },
  {
    'title': 'Fourth result',
    'description': 'Should not be sent',
    'url': 'https://fourth.example',
  },
];
