import 'package:freelexity/services/search/brave/brave_search_provider.dart';
import 'package:freelexity/services/search/google/google_search_service.dart';
import 'package:freelexity/services/search/search_service.dart';
import 'package:freelexity/services/search/web_scraper_service.dart';
import 'package:http/http.dart' as http;

SearchService _searchService() => SearchService(httpClient: http.Client());

GoogleSearchService _google() => GoogleSearchService(client: http.Client());

final timeoutCases = <(String, int, Future<void> Function())>[
  (
    'reading a web page',
    8,
    () => WebScraperService().scrapeContent('https://example.com'),
  ),
  ('searching', 15, () => _searchService().search('jaguar')),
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
