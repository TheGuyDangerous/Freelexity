import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search_service.dart';

class InstantSearch extends Fake implements SearchService {
  @override
  Future<List<Map<String, dynamic>>> getBasicSearchResults(
    String query,
  ) async => [];

  @override
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
  }) async => {
    'query': query,
    'summary': 'The jaguar is a large cat. ' * 20,
    'searchResults': [
      {
        'title': 'Jaguar, the largest cat of the Americas and its habitat',
        'url': 'https://example.com/jaguar',
        'scrapedContent': 'The jaguar is a large cat species. ' * 20,
      },
    ],
  };
}
