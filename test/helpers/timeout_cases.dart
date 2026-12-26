import 'package:freelexity/models/ambiguity_detection_model.dart';
import 'package:freelexity/services/brave_search_provider.dart';
import 'package:freelexity/services/determiner_agent_service.dart';
import 'package:freelexity/services/disambiguation_agent_service.dart';
import 'package:freelexity/services/google_search_service.dart';
import 'package:freelexity/services/search_service.dart';
import 'package:freelexity/services/web_scraper_service.dart';
import 'package:freelexity/services/whisper_service.dart';
import 'package:http/http.dart' as http;

const _ambiguous = AmbiguityDetectionResult(
  isAmbiguous: true,
  confidenceScore: 1,
  ambiguityType: 'homonym',
  originalQuery: 'jaguar',
);

SearchService _searchService() => SearchService(httpClient: http.Client());

GoogleSearchService _google() => GoogleSearchService(client: http.Client());

final timeoutCases = <(String, int, Future<void> Function())>[
  (
    'reading a web page',
    8,
    () => WebScraperService().scrapeContent('https://example.com'),
  ),
  ('searching', 15, () => _searchService().getBasicSearchResults('jaguar')),
  ('searching for images', 15, () => _searchService().searchImages('jaguar')),
  ('searching with Google', 15, () => _google().search('jaguar')),
  (
    'searching for images with Google',
    15,
    () => _google().searchImages('jaguar'),
  ),
  (
    'checking an API key',
    15,
    () => _searchService().validateBraveApiKey('key'),
  ),
  (
    'looking for ambiguity',
    30,
    () => DeterminerAgentService().detectAmbiguity('jaguar'),
  ),
  (
    'asking for the options',
    30,
    () => DisambiguationAgentService().generateOptions(_ambiguous, []),
  ),
  ('transcribing a recording', 30, () => WhisperService().transcribeAudio([1])),
];

final retryCases = <(String, Future<void> Function(http.Client))>[
  (
    'Brave',
    (client) =>
        BraveSearchProvider(apiKey: 'key', client: client).search('jaguar'),
  ),
  (
    'Google',
    (client) => GoogleSearchService(client: client).searchImages('jaguar'),
  ),
];
