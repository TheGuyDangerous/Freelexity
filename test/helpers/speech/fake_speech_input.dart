import 'dart:async';

import 'package:freelexity/services/voice_assistant/listening/speech_input.dart';

class FakeSpeechInput implements SpeechInput {
  SpeechReadiness readiness = SpeechReadiness.ready;
  Completer<SpeechReadiness>? prepareGate;
  Object? startError;

  String finalWords = '';
  Completer<String>? stopGate;
  Object? stopError;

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
