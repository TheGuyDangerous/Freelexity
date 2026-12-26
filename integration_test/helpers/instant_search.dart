import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/search/search_answer_builder.dart';
import 'package:freelexity/services/search/search_service.dart';

class InstantSearch extends Fake implements SearchService {
  @override
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
    ValueChanged<Map<String, dynamic>>? onDraft,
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
