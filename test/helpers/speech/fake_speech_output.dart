import 'dart:async';

import 'package:freelexity/services/voice_assistant/speaking/speech_output.dart';

class FakeSpeechOutput implements SpeechOutput {
  bool autoFinish = false;
  Object? speakError;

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
