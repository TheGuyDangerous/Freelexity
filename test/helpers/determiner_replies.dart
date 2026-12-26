import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/services/determiner_agent_service.dart';
import 'package:http/http.dart' as http;

import 'json_replies.dart';

Future<AmbiguityDetectionResult> detect(
  String query,
  http.Response reply, [
  List<http.Request>? requests,
]) =>
    DeterminerAgentService(client: replyingClient(reply, requests))
        .detectAmbiguity(query);
