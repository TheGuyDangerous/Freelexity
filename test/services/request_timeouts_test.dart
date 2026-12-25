// A connection that never answers must not leave the app waiting forever.
import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/services/determiner_agent_service.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:freelexity/services/whisper_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(
      {'braveApiKey': 'key', 'groqApiKey': 'key'}));

  const ambiguous = AmbiguityDetectionResult(
    isAmbiguous: true,
    confidenceScore: 1,
    ambiguityType: 'homonym',
    originalQuery: 'jaguar',
  );

  for (final (name, seconds, request)
      in <(String, int, Future<void> Function())>[
    (
      'reading a web page',
      8,
      () => WebScraperService().scrapeContent('https://example.com'),
    ),
    (
      'searching',
      15,
      () => SearchService().getBasicSearchResults('jaguar'),
    ),
    (
      'checking an API key',
      15,
      () => SearchService().validateBraveApiKey('key'),
    ),
    (
      'looking for ambiguity',
      30,
      () => DeterminerAgentService().detectAmbiguity('jaguar'),
    ),
    (
      'asking for the options',
      30,
      () => DisambiguationAgentService().generateOptions(ambiguous, []),
    ),
    (
      'transcribing a recording',
      30,
      () => WhisperService().transcribeAudio([1]),
    ),
  ]) {
    test('$name ends after $seconds seconds without an answer', () {
      fakeAsync((async) {
        var sent = false;
        var ended = false;
        http.runWithClient(
          () async {
            try {
              await request();
            } catch (_) {}
            ended = true;
          },
          () => MockClient((_) {
            sent = true;
            return Completer<http.Response>().future;
          }),
        );
        async.elapse(Duration(seconds: seconds - 1));
        expect(sent, isTrue);
        expect(ended, isFalse);

        async.elapse(const Duration(seconds: 2));
        expect(ended, isTrue);
      });
    });
  }
}
