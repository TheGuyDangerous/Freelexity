import 'dart:async';

import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';

class FakeAnswerEngine implements AnswerEngine {
  List<AnswerSource> sources = const [
    AnswerSource(
      title: 'Paris - Wikipedia',
      url: 'https://en.wikipedia.org/wiki/Paris',
      snippet: 'Paris is the capital of France.',
    ),
  ];
  String summary = '**Paris** is the capital of France.';
  Object? searchError;
  Object? summarizeError;
  Completer<List<AnswerSource>>? searchGate;
  Completer<String>? summarizeGate;

  final List<String> searched = [];
  final List<String> summarized = [];

  @override
  Future<List<AnswerSource>> search(String query) async {
    searched.add(query);
    if (searchError != null) throw searchError!;
    if (searchGate != null) return searchGate!.future;
    return sources;
  }

  @override
  Future<String> summarize(String query, List<AnswerSource> sources) async {
    summarized.add(query);
    if (summarizeError != null) throw summarizeError!;
    if (summarizeGate != null) return summarizeGate!.future;
    return summary;
  }
}
