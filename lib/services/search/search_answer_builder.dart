import 'package:flutter/foundation.dart';

import '../../models/answer_source.dart';
import '../llm/summarizer.dart';
import 'answer_content.dart';
import 'web_scraper_service.dart';

enum SearchStage { searching, reading, summarizing }

class SearchAnswerBuilder {
  final WebScraperService scraper;
  final Summarizer summarizer;

  const SearchAnswerBuilder({required this.scraper, required this.summarizer});

  Future<Map<String, dynamic>> build(
    String query,
    List<Map<String, dynamic>> searchResults, {
    ValueChanged<SearchStage>? onStage,
  }) async {
    final found = searchResults.map(AnswerSource.fromSearchResult).toList();
    if (found.any((source) => !source.isLinkHidden)) {
      onStage?.call(SearchStage.reading);
    }
    final sources = await Future.wait(found.map(_readPage));

    onStage?.call(SearchStage.summarizing);
    final summary = await summarizer.summarize(
      content: answerContent(sources),
      query: query,
    );
    return {
      'query': query,
      'searchResults': [for (final source in sources) source.toSearchResult()],
      'summary': summary,
    };
  }

  Future<AnswerSource> _readPage(AnswerSource source) async {
    if (source.isLinkHidden) return source;
    final page = await scraper.scrapeContent(source.url);
    if (WebScraperService.isFailure(page)) return source;
    return source.withContent(_firstPart(page));
  }

  String _firstPart(String content) {
    final text = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.length < 500 ? text : text.substring(0, 500);
  }
}
