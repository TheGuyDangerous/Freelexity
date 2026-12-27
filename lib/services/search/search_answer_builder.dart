import 'package:flutter/foundation.dart';

import '../../models/answer_source.dart';
import '../../models/search_stage.dart';
import '../../utils/answer_timing.dart';
import '../llm/summarizer.dart';
import 'answer_content.dart';
import 'web_scraper_service.dart';

class SearchAnswerBuilder {
  static const Duration _readingLimit = Duration(seconds: 2);
  static const int _pageLength = 1200;

  final WebScraperService scraper;
  final Summarizer summarizer;

  const SearchAnswerBuilder({required this.scraper, required this.summarizer});

  Future<Map<String, dynamic>> build(
    String query,
    List<Map<String, dynamic>> searchResults, {
    List<String> questions = const [],
    ValueChanged<SearchStage>? onStage,
    ValueChanged<Map<String, dynamic>>? onDraft,
  }) async {
    final found = searchResults.map(AnswerSource.fromSearchResult).toList();
    AnswerTiming.mark('results');
    onDraft?.call(_answer(query, found, questions));
    if (found.any((source) => !source.isLinkHidden)) {
      onStage?.call(SearchStage.reading);
    }
    final sources = await Future.wait(found.map(_readPage));

    onStage?.call(SearchStage.summarizing);
    final answer = _answer(query, sources, questions);
    answer['summary'] = await summarizer.summarize(
      content: answerContent(sources),
      query: query,
      onModel: (model) => answer['model'] = model,
      onText: (text) {
        AnswerTiming.mark('first words');
        onDraft?.call({...answer, 'summary': text});
      },
    );
    AnswerTiming.mark('last word');
    return answer;
  }

  Future<Map<String, dynamic>> chat(String text) async {
    final answer = _answer(text, const []);
    answer['summary'] = await summarizer.chat(
      text,
      onModel: (model) => answer['model'] = model,
    );
    return answer;
  }

  Map<String, dynamic> _answer(
    String query,
    List<AnswerSource> sources, [
    List<String> questions = const [],
  ]) => {
    'query': query,
    'relatedQuestions': questions,
    'searchResults': [for (final source in sources) source.toSearchResult()],
    'summary': '',
  };

  Future<AnswerSource> _readPage(AnswerSource source) async {
    if (source.isLinkHidden) return source;
    final page = await scraper
        .scrapeContent(source.url)
        .timeout(_readingLimit, onTimeout: () => '');
    if (page.isEmpty || WebScraperService.isFailure(page)) return source;
    return source.withContent(_firstPart(page));
  }

  String _firstPart(String content) {
    final text = content.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.length < _pageLength ? text : text.substring(0, _pageLength);
  }
}
