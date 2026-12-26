import 'dart:async';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_input.dart';

class DeviceSpeechEvents {
  static const _noSpeechErrors = {'error_no_match', 'error_speech_timeout'};

  SpeechInputCallbacks? _callbacks;
  Completer<String> _final = Completer<String>();
  String _words = '';
  bool _active = false;

  bool get isActive => _active;
  String get words => _words;
  Future<String> get finalWords => _final.future;

  void open(SpeechInputCallbacks callbacks) {
    _callbacks = callbacks;
    _final = Completer<String>();
    _words = '';
    _active = true;
  }

  void close() => _active = false;

  void drop() {
    _active = false;
    _complete('');
  }

  void onResult(SpeechRecognitionResult result) {
    if (!_active) return;
    _words = result.recognizedWords;
    _callbacks?.onWords(_words);
    if (result.finalResult) {
      _complete(_words);
      _callbacks?.onEnd();
    }
  }

  void onStatus(String status) {
    if (!_active) return;
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _callbacks?.onEnd();
    }
    if (status == SpeechToText.doneStatus) _complete(_words);
  }

  void onError(SpeechRecognitionError error) {
    if (!_active) return;
    _complete(_words);
    final kind = _noSpeechErrors.contains(error.errorMsg)
        ? SpeechInputErrorKind.noSpeech
        : SpeechInputErrorKind.failed;
    _callbacks?.onError(SpeechInputException(kind, error.errorMsg));
  }

  void onLevel(double rmsDb) {
    if (!_active) return;
    _callbacks?.onLevel(((rmsDb + 2) / 12).clamp(0.0, 1.0));
  }

  void _complete(String words) {
    if (!_final.isCompleted) _final.complete(words);
  }
}
