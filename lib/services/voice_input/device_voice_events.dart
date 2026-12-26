import 'dart:async';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'timed_wait.dart';
import 'voice_engine.dart';

class DeviceVoiceEvents {
  static const Duration _openTimeout = Duration(seconds: 1);
  static const Duration _resultTimeout = Duration(milliseconds: 1500);
  static const Duration _errorDelay = Duration(milliseconds: 100);
  static const _nothingHeard = {'error_no_match', 'error_speech_timeout'};

  VoiceEngineEvents? _events;
  String _words = '';
  bool _open = false;
  bool _final = false;
  TimedWait? _opening;
  TimedWait? _finishing;
  Timer? _ending;

  Future<void> open(
    VoiceEngineEvents events,
    Future<void> Function() listen,
  ) async {
    _events = events;
    _words = '';
    _open = false;
    _final = false;
    _ending = null;
    final opening = _opening = TimedWait(_openTimeout);
    try {
      await listen();
      await opening.done;
      if (!_open) throw StateError('The recogniser did not start listening');
    } finally {
      opening.end();
    }
  }

  void close() {
    _open = false;
    _ending?.cancel();
  }

  Future<String> finalWords() async {
    if (!_final) await (_finishing = TimedWait(_resultTimeout)).done;
    _events = null;
    return _words;
  }

  void drop() {
    _events = null;
    close();
    _opening?.end();
    _finishing?.end();
  }

  void onResult(SpeechRecognitionResult result) {
    final events = _events;
    if (events == null) return;
    if (result.recognizedWords.isNotEmpty) _words = result.recognizedWords;
    events.onWords(_words);
    if (result.finalResult) {
      _final = true;
      _finishing?.end();
    }
  }

  void onStatus(String status) {
    if (_events == null) return;
    if (status == SpeechToText.listeningStatus) {
      _open = true;
      _opening?.end();
    } else if (_open &&
        (status == SpeechToText.notListeningStatus ||
            status == SpeechToText.doneStatus)) {
      _ending ??= Timer(_errorDelay, () => _events?.onStopped());
    }
  }

  void onError(SpeechRecognitionError error) {
    if (_events == null) return;
    _ending?.cancel();
    if (!_open) {
      _opening?.end();
    } else if (_nothingHeard.contains(error.errorMsg)) {
      _events?.onStopped();
    } else {
      _events?.onError(error.errorMsg);
    }
  }
}
