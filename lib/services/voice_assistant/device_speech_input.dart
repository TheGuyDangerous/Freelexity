import 'dart:async';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import 'speech_input.dart';

/// [SpeechInput] backed by the phone's own recogniser (`speech_to_text`).
class DeviceSpeechInput implements SpeechInput {
  DeviceSpeechInput({
    stt.SpeechToText? speech,
    this.listenFor = const Duration(seconds: 30),
    this.pauseFor = const Duration(seconds: 3),
    this.finalResultTimeout = const Duration(seconds: 2),
  }) : _speech = speech ?? stt.SpeechToText();

  final stt.SpeechToText _speech;

  /// Longest single question.
  final Duration listenFor;

  /// How long a pause ends the question.
  final Duration pauseFor;

  /// How long [stop] waits for the recogniser's final result before it
  /// settles for the last partial words.
  final Duration finalResultTimeout;

  SpeechInputCallbacks? _callbacks;
  Completer<String>? _final;
  String _words = '';
  bool _active = false;

  /// Errors the Android recogniser reports when it heard nothing usable.
  static const _noSpeechErrors = {'error_no_match', 'error_speech_timeout'};

  @override
  Future<SpeechReadiness> prepare() async {
    final ready = await _speech.initialize(
      onError: _handleError,
      onStatus: _handleStatus,
    );
    if (ready) return SpeechReadiness.ready;
    // initialize() asks for the mic permission itself; it also fails when the
    // device has no recogniser, which is a different message for the user.
    return await _speech.hasPermission
        ? SpeechReadiness.unavailable
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(SpeechInputCallbacks callbacks) async {
    _callbacks = callbacks;
    _words = '';
    _final = Completer<String>();
    _active = true;
    try {
      await _speech.listen(
        onResult: _handleResult,
        onSoundLevelChange: _handleLevel,
        listenFor: listenFor,
        pauseFor: pauseFor,
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.search,
        ),
      );
    } catch (e) {
      _active = false;
      rethrow;
    }
  }

  @override
  Future<String> stop() async {
    final pending = _final;
    if (!_active || pending == null) return _words;
    if (_speech.isListening) await _speech.stop();
    final words = await pending.future
        .timeout(finalResultTimeout, onTimeout: () => _words);
    _active = false;
    return words.trim().isEmpty ? _words : words;
  }

  @override
  Future<void> cancel() async {
    _active = false;
    _completeFinal('');
    await _speech.cancel();
  }

  void _handleResult(SpeechRecognitionResult result) {
    if (!_active) return;
    _words = result.recognizedWords;
    _callbacks?.onWords(_words);
    if (result.finalResult) {
      _completeFinal(_words);
      _callbacks?.onEnd();
    }
  }

  void _handleStatus(String status) {
    if (!_active) return;
    if (status == stt.SpeechToText.doneStatus ||
        status == stt.SpeechToText.notListeningStatus) {
      _callbacks?.onEnd();
    }
    if (status == stt.SpeechToText.doneStatus) _completeFinal(_words);
  }

  void _handleError(SpeechRecognitionError error) {
    if (!_active) return;
    _completeFinal(_words);
    final kind = _noSpeechErrors.contains(error.errorMsg)
        ? SpeechInputErrorKind.noSpeech
        : SpeechInputErrorKind.failed;
    _callbacks?.onError(SpeechInputException(kind, error.errorMsg));
  }

  void _handleLevel(double level) {
    if (!_active) return;
    _callbacks?.onLevel(normalizeRmsDb(level));
  }

  void _completeFinal(String words) {
    final pending = _final;
    if (pending != null && !pending.isCompleted) pending.complete(words);
  }

  /// Android reports the input level as RMS dB, roughly -2 (quiet) to 10
  /// (loud). Maps that to 0..1.
  static double normalizeRmsDb(double rmsDb) =>
      ((rmsDb + 2) / 12).clamp(0.0, 1.0).toDouble();
}
