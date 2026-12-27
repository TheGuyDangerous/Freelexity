import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/llm/summarizer.dart';
import 'package:freelexity/services/search/search_answer_builder.dart';
import 'package:freelexity/models/search_stage.dart';
import 'package:freelexity/services/search/search_provider.dart';
import 'package:freelexity/services/search/search_service.dart';

import '../../test/helpers/search/fake_scraper.dart';

class ClaudeSearch extends Fake implements SearchService {
  final _builder = SearchAnswerBuilder(
    scraper: FakeScraper(otherPage: (_) => 'The jaguar is a large cat.'),
    summarizer: Summarizer(),
  );

  @override
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
    ValueChanged<Map<String, dynamic>>? onDraft,
  }) => _builder.build(
    query,
    [
      {'title': 'Jaguar', 'url': 'https://en.wikipedia.org/wiki/Jaguar'},
      {'title': 'Panthera onca', 'url': 'https://www.iucnredlist.org/jaguar'},
    ],
    onStage: onStage,
    onDraft: onDraft,
  );

  @override
  Future<List<Map<String, String?>>> searchImages(
    String query, {
    int maxResults = 5,
    IsCancelled isCancelled = neverCancelled,
  }) async => [];
}
