import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:freelexity/services/search/search_provider.dart';
import 'package:freelexity/services/search/search_service.dart';

class InstantSearch extends Fake implements SearchService {
  final List<Map<String, String?>> images;

  InstantSearch({this.images = const []});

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

  @override
  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  }) async => images;
}
