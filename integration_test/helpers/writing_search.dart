import 'package:flutter/widgets.dart';
import 'package:freelexity/models/search_stage.dart';

import '../pictures/sample_answer.dart';
import 'instant_search.dart';

class WritingSearch extends InstantSearch {
  final String text;

  WritingSearch({this.text = sampleText});

  @override
  Future<Map<String, dynamic>?> performSearch(
    BuildContext context,
    String query, {
    ValueChanged<SearchStage>? onStage,
    ValueChanged<Map<String, dynamic>>? onDraft,
  }) async {
    onStage?.call(SearchStage.summarizing);
    final words = text.split(' ');
    for (var count = 1; count <= words.length; count++) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      onDraft?.call(_answer(query, words.take(count).join(' ')));
    }
    return _answer(query, text);
  }

  Map<String, dynamic> _answer(String query, String summary) => {
    'query': query,
    'model': 'llava:7b',
    'summary': summary,
    'searchResults': sampleSources,
  };
}
