import 'package:flutter/foundation.dart';

import '../llm/summarizer.dart';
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
    ValueChanged<Map<String, dynamic>>? onDraft,
  }) async {
    onStage?.call(SearchStage.reading);
    final results = await Future.wait(searchResults.take(5).map(_readPage));
    final content = results.map((r) => r['scrapedContent'] ?? '').join(' ');

    onStage?.call(SearchStage.summarizing);
    final answer = {'query': query, 'searchResults': results};
    answer['summary'] = await summarizer.summarize(
      content: content,
      query: query,
      onModel: (model) => answer['model'] = model,
      onText: (text) => onDraft?.call({...answer, 'summary': text}),
    );
    return answer;
  }

  Future<Map<String, dynamic>> _readPage(Map<String, dynamic> result) async {
    try {
      final page = await scraper.scrapeContent(result['url'] as String);
      final text = WebScraperService.isFailure(page)
          ? '${result['description'] ?? ''}'
          : page;
      result['scrapedContent'] = _firstPart(text);
    } catch (e) {
      debugPrint('Error processing content for ${result['url']}: $e');
    }
    return result;
  }

  String _firstPart(String content) {
    final text = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.length < 500 ? text : text.substring(0, 500);
  }
}
