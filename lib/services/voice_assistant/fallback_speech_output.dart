import 'package:flutter/foundation.dart';

import 'speech_output.dart';

class FallbackSpeechOutput implements SpeechOutput {
  final SpeechOutput primary;
  final SpeechOutput fallback;
  int _speech = 0;

  FallbackSpeechOutput({required this.primary, required this.fallback});

  @override
  Future<void> speak(String text) async {
    final speech = ++_speech;
    try {
      await primary.speak(text);
    } catch (e) {
      debugPrint('Speaking with the fallback voice: $e');
      if (speech != _speech) return;
      await fallback.speak(text);
    }
  }

  @override
  Future<void> stop() async {
    _speech++;
    await Future.wait([primary.stop(), fallback.stop()]);
  }
}
