import 'package:flutter/foundation.dart';

import '../../../services/voice_assistant/listening/speech_input.dart';
import '../../../services/voice_input/voice_engine.dart';
import 'voice_input_status.dart';
import 'voice_microphone.dart';
import 'voice_timers.dart';

class VoiceSession {
  final VoiceEngine engine;
  final ValueChanged<String> onWords;
  final VoidCallback onStopped;
  final VoidCallback onFailed;
  late final microphone = VoiceMicrophone(engine);
  late final timers = VoiceTimers(onTimeUp: onStopped);

  VoiceInputProblem? problem;
  bool isOver = false;
  bool hasStopped = false;
  String _words = '';

  VoiceSession({
    required this.engine,
    required this.onWords,
    required this.onStopped,
    required this.onFailed,
  });

  Future<void> prepare() async {
    try {
      problem = switch (await engine.prepare()) {
        SpeechReadiness.ready => null,
        SpeechReadiness.permissionDenied => VoiceInputProblem.permissionDenied,
        SpeechReadiness.unavailable => VoiceInputProblem.unavailable,
      };
    } catch (error) {
      debugPrint('Voice input is unavailable: $error');
      problem = VoiceInputProblem.unavailable;
    }
  }

  Future<void> open() async {
    final events = VoiceEngineEvents(
      onWords: _hearWords,
      onSpeech: () {
        if (!isOver) timers.hearSpeech();
      },
      onStopped: _stop,
      onError: _fail,
    );
    try {
      await microphone.open(events);
    } catch (error) {
      debugPrint('Voice input could not start: $error');
      problem = VoiceInputProblem.failed;
    }
  }

  void _hearWords(String words) {
    if (isOver || words == _words || words.trim().isEmpty) return;
    _words = words;
    timers.hearSpeech();
    onWords(words);
  }

  void _stop() {
    hasStopped = true;
    if (!isOver) onStopped();
  }

  void _fail(Object error) {
    if (isOver || !microphone.isOpen) return;
    debugPrint('Voice input failed: $error');
    problem = VoiceInputProblem.failed;
    onFailed();
  }

  Future<void> stop() {
    timers.stop();
    return microphone.stop();
  }

  Future<void> drop() {
    timers.stop();
    return microphone.drop();
  }

  Future<String> result({required bool automatic}) async {
    final silent = automatic && !timers.heardSpeech;
    try {
      final words = await engine.result(silent: silent);
      if (words.trim().isNotEmpty) return words;
    } catch (error) {
      debugPrint('Could not transcribe the voice input: $error');
      problem = VoiceInputProblem.transcriptionFailed;
      return '';
    }
    if (_words.isEmpty && automatic) problem = VoiceInputProblem.nothingHeard;
    return _words;
  }
}
