import 'dart:async';

import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'voice_engine.dart';

/// [VoiceEngine] on the phone's own recogniser.
class DeviceVoiceEngine implements VoiceEngine {
  DeviceVoiceEngine({SpeechToText? speech})
      : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  /// How long to wait for the microphone to report that it is on.
  static const Duration _openTimeout = Duration(seconds: 1);

  /// How long to wait for the final words after the microphone closed.
  static const Duration _resultTimeout = Duration(milliseconds: 1500);

  /// iOS reports an error just after "done". This waits for it, so a failure is
  /// not mistaken for a normal end.
  static const Duration _errorDelay = Duration(milliseconds: 100);

  /// What the recogniser reports when it heard nothing it could understand.
  static const _nothingHeard = {'error_no_match', 'error_speech_timeout'};

  VoiceEngineEvents? _events;
  String _words = '';

  /// Whether the recogniser said that this session's microphone is on, and it
  /// was not told to stop. Otherwise its reports are about an older session or
  /// no surprise.
  bool _open = false;
  bool _final = false;

  /// Ends the wait in [start] or [result].
  _Wait? _opening;
  _Wait? _finishing;

  /// Reports the end once [_errorDelay] has passed.
  Timer? _ending;

  @override
  Future<SpeechReadiness> prepare() async {
    final ready = await _speech.initialize(
      onError: _onError,
      onStatus: _onStatus,
    );
    // The plugin is one shared object that keeps the listeners of its first
    // initialize() call, which may belong to a screen that is gone.
    _speech
      ..errorListener = _onError
      ..statusListener = _onStatus;
    if (ready) return SpeechReadiness.ready;
    return await _speech.hasPermission
        ? SpeechReadiness.unavailable
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(VoiceEngineEvents events) async {
    _events = events;
    _words = '';
    _open = false;
    _final = false;
    _ending = null;
    final opening = _opening = _Wait(_openTimeout);
    try {
      await _speech.listen(onResult: _onResult);
      await opening.done;
      if (!_open) throw StateError('The recogniser did not start listening');
    } finally {
      opening.end();
    }
  }

  @override
  Future<void> stop() {
    _open = false;
    _ending?.cancel();
    return _speech.stop();
  }

  @override
  Future<String> result({bool silent = false}) async {
    // The final words can come after the "done" status, so only they count.
    if (!_final) await (_finishing = _Wait(_resultTimeout)).done;
    _events = null;
    return _words;
  }

  @override
  Future<void> cancel() async {
    _events = null;
    _open = false;
    _ending?.cancel();
    _opening?.end();
    _finishing?.end();
    await _speech.cancel();
  }

  @override
  Future<void> dispose() async {}

  void _onResult(SpeechRecognitionResult result) {
    final events = _events;
    if (events == null) return;
    // An empty final result does not take back the words before it.
    if (result.recognizedWords.isNotEmpty) _words = result.recognizedWords;
    events.onWords(_words);
    if (result.finalResult) {
      _final = true;
      _finishing?.end();
    }
  }

  void _onStatus(String status) {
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

  void _onError(SpeechRecognitionError error) {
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

/// A wait that ends on [end] or after a timeout, and leaves no timer behind.
class _Wait {
  _Wait(Duration timeout) {
    _timer = Timer(timeout, end);
  }

  late final Timer _timer;
  final _completer = Completer<void>();

  Future<void> get done => _completer.future;

  void end() {
    _timer.cancel();
    if (!_completer.isCompleted) _completer.complete();
  }
}
