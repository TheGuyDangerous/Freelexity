import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../services/voice_input/audio_session.dart';
import '../../utils/audio_helpers.dart';
import '../../utils/spoken_text.dart';

class AnswerReader with ChangeNotifier {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isSpeaking = false;

  AnswerReader() {
    initializeTts(_flutterTts);
  }

  bool get isSpeaking => _isSpeaking;

  Future<void> toggle(String text) async {
    if (_isSpeaking) return stop();
    _setSpeaking(true);
    _flutterTts.setCompletionHandler(() => _setSpeaking(false));
    await speakAloud(
      _flutterTts,
      toSpokenText(text, maxChars: text.length + 1),
    );
  }

  Future<void> stop() async {
    if (!_isSpeaking) return;
    _setSpeaking(false);
    await _flutterTts.stop();
    await releaseAudioSession();
  }

  void _setSpeaking(bool value) {
    _isSpeaking = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _flutterTts.setCompletionHandler(() {});
    unawaited(_flutterTts.stop());
    super.dispose();
  }
}
