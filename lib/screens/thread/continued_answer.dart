import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/answer_source.dart';
import '../../models/search_stage.dart';
import '../../models/thread_part.dart';
import '../../models/thread_section.dart';
import '../../services/llm/on_device/model_writer.dart';
import '../../services/llm/summarizer.dart';
import '../../services/search/answer_content.dart';
import '../../services/search/search_error.dart';
import 'answer_pace.dart';

Future<void> continueAnswer(
  ThreadSection section, {
  required Summarizer summarizer,
  required void Function(VoidCallback change) update,
}) async {
  final cutOff = section.summary!;
  final sources = (section.searchResults ?? const []).map(
    AnswerSource.fromSearchResult,
  );
  final pace = AnswerPace((text) => update(() => section.summary = text));
  update(() {
    section.cutOffSummary = cutOff;
    section.problem = null;
    section.loading.add(ThreadPart.answer);
    section.showStage(SearchStage.summarizing);
  });
  var answer = cutOff;
  try {
    final prefs = await SharedPreferences.getInstance();
    answer = await summarizer.summarize(
      content: answerContent(sources.toList()),
      query: section.query,
      cutOffAnswer: cutOff,
      onText: (prefs.getBool('writeAnswerLive') ?? true) ? pace.add : null,
    );
  } on AnswerStoppedException {
    debugPrint('Another question stopped the answer');
  } catch (e) {
    section.problem = searchErrorMessage(e);
  }
  pace.stop();
  update(() {
    section.summary = answer;
    section.cutOffSummary = null;
    section.loading.remove(ThreadPart.answer);
  });
}
