import 'dart:async';

import 'package:freelexity/models/voice_assistant_models.dart';
import 'package:freelexity/services/voice_assistant/answer_engine.dart';
import 'package:freelexity/services/voice_assistant/speech_input.dart';
import 'package:freelexity/services/voice_assistant/speech_output.dart';

/// A [SpeechInput] the test drives by hand: it records calls and exposes the
/// callbacks so a test can "say" words, change the level or end the input.
class FakeSpeechInput implements SpeechInput {
  SpeechReadiness readiness = SpeechReadiness.ready;
  Completer<SpeechReadiness>? prepareGate;
  Object? startError;

  /// What [stop] returns unless [stopGate] or [stopError] is set.
  String finalWords = '';
  Completer<String>? stopGate;
  Object? stopError;

  /// Thrown by [cancel] after it was counted, like a plugin that fails to
  /// release the microphone.
  Object? cancelError;

  SpeechInputCallbacks? callbacks;
  int prepareCalls = 0;
  int startCalls = 0;
  int stopCalls = 0;
  int cancelCalls = 0;

  @override
  Future<SpeechReadiness> prepare() {
    prepareCalls++;
    return prepareGate?.future ?? Future.value(readiness);
  }

  @override
  Future<void> start(SpeechInputCallbacks callbacks) async {
    startCalls++;
    if (startError != null) throw startError!;
    this.callbacks = callbacks;
  }

  @override
  Future<String> stop() async {
    stopCalls++;
    if (stopError != null) throw stopError!;
    if (stopGate != null) return stopGate!.future;
    return finalWords;
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    if (cancelError != null) throw cancelError!;
  }

  void say(String words) => callbacks!.onWords(words);
  void level(double level) => callbacks!.onLevel(level);
  void end() => callbacks!.onEnd();
  void fail(SpeechInputException error) => callbacks!.onError(error);
}

/// An [AnswerEngine] that answers from canned data, or waits on a gate so a
/// test can look at the in-between state.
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

/// A [SpeechOutput] whose speech only ends when the test calls [finish] (or
/// straight away when [autoFinish] is true).
class FakeSpeechOutput implements SpeechOutput {
  bool autoFinish = false;
  Object? speakError;

  /// Thrown by [stop] (after the speech ended), like an engine that fails to
  /// report the stop.
  Object? stopError;
  final List<String> spoken = [];
  int stopCalls = 0;
  Completer<void>? _speaking;

  bool get isSpeaking => _speaking != null && !_speaking!.isCompleted;

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
    if (speakError != null) throw speakError!;
    if (autoFinish) return;
    _speaking = Completer<void>();
    return _speaking!.future;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    finish();
    if (stopError != null) throw stopError!;
  }

  void finish() {
    if (isSpeaking) _speaking!.complete();
  }
}
