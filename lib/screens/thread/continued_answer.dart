import 'package:flutter/foundation.dart';

import '../../models/answer_source.dart';
import '../../models/thread_part.dart';
import '../../models/thread_section.dart';
import '../../services/llm/summarizer.dart';
import '../../services/search/answer_content.dart';

Future<void> continueAnswer(
  ThreadSection section, {
  required Summarizer summarizer,
  required void Function(VoidCallback change) update,
}) async {
  final cutOff = section.summary!;
  final sources = (section.searchResults ?? const []).map(
    AnswerSource.fromSearchResult,
  );
  update(() => section.loading.add(ThreadPart.answer));
  var answer = cutOff;
  try {
    answer = await summarizer.summarize(
      content: answerContent(sources.toList()),
      query: section.query,
      cutOffAnswer: cutOff,
      onText: (text) => update(() => section.summary = text),
    );
  } catch (e) {
    debugPrint('Could not continue the answer: $e');
  }
  update(() {
    section.summary = answer;
    section.loading.remove(ThreadPart.answer);
  });
}
