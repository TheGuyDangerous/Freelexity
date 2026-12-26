import 'package:flutter/foundation.dart';

import '../../../services/voice_assistant/speaking/speech_output.dart';

class AnswerSpeaker {
  final SpeechOutput _speechOutput;

  AnswerSpeaker(this._speechOutput);

  Future<void> speak(String text) async {
    try {
      await _speechOutput.speak(text);
    } catch (e) {
      debugPrint('Voice assistant could not speak the answer: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _speechOutput.stop();
    } catch (e) {
      debugPrint('Voice assistant could not stop speaking: $e');
    }
  }
}
