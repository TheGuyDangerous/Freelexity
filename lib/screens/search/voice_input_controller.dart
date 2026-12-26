import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../services/voice_input/voice_engine.dart';

enum VoiceInputStatus {
  /// The microphone is off and nothing is going on.
  idle,

  /// Asking for the permission or opening the microphone.
  starting,

  /// The microphone is on.
  listening,

  /// Closing the microphone. It may still be on.
  stopping,

  /// The microphone is off; the final words are being worked out.
  processing,
}

/// Why voice input ended without words.
enum VoiceInputProblem {
  permissionDenied,
  unavailable,
  nothingHeard,
  failed,
  transcriptionFailed,
}

/// Voice input for the search field.
///
/// It opens the microphone on [start] and makes sure it closes again: after
/// [silenceTimeout] without new speech, after [noSpeechTimeout] when nothing
/// was said, after [maxDuration] in any case, when the engine ends by itself
/// or fails, and on [stop], [cancel] and [dispose]. The rules are the same for
/// the phone's recogniser and for Whisper.
///
/// [isListening] stays true until the engine confirms that the microphone is
/// closed, so the stop button never disappears while it is on.
class VoiceInputController extends ChangeNotifier {
  VoiceInputController({
    required this.deviceEngine,
    required this.whisperEngine,
    required this.onWords,
    required this.onFinished,
    this.silenceTimeout = const Duration(seconds: 3),
    this.noSpeechTimeout = const Duration(seconds: 5),
    this.maxDuration = const Duration(minutes: 1),
  });

  final VoiceEngine deviceEngine;
  final VoiceEngine whisperEngine;

  /// Receives the words so far, and the final ones just before [onFinished].
  final ValueChanged<String> onWords;

  /// Called once at the end of a session that has words, with those words.
  /// Not called after [cancel].
  final ValueChanged<String> onFinished;

  final Duration silenceTimeout;
  final Duration noSpeechTimeout;
  final Duration maxDuration;

  /// Whether the next [start] records for Whisper instead of using the
  /// phone's recogniser.
  bool useWhisper = false;

  VoiceInputStatus _status = VoiceInputStatus.idle;
  VoiceInputProblem? _problem;

  /// The engine of the current session.
  late VoiceEngine _engine;

  /// Changes with every [start] and [cancel], so whatever still arrives for an
  /// older session is ignored.
  int _session = 0;
  String _words = '';
  bool _heardSpeech = false;

  /// Completes when a started [VoiceEngine.start] is done, one way or another.
  Completer<void>? _opened;

  /// Completes when the microphone is closed, while [_status] is stopping.
  Future<void>? _closing;
  Timer? _quietTimer;
  Timer? _maxTimer;
  bool _disposed = false;

  VoiceInputStatus get status => _status;

  /// Whether the microphone is on, or may be.
  bool get isListening => switch (_status) {
    VoiceInputStatus.starting ||
    VoiceInputStatus.listening ||
    VoiceInputStatus.stopping => true,
    VoiceInputStatus.idle || VoiceInputStatus.processing => false,
  };

  /// Whether the words are still being worked out after listening.
  bool get isProcessing => _status == VoiceInputStatus.processing;

  /// Why the last session failed, until the next one or [clearProblem].
  VoiceInputProblem? get problem => _problem;

  void clearProblem() {
    if (_problem == null) return;
    _problem = null;
    _notify();
  }

  /// Opens the microphone. Does nothing unless [status] is idle.
  Future<void> start() async {
    if (_disposed || _status != VoiceInputStatus.idle) return;
    final session = ++_session;
    final engine = _engine = useWhisper ? whisperEngine : deviceEngine;
    _words = '';
    _heardSpeech = false;
    _problem = null;
    _setStatus(VoiceInputStatus.starting);

    try {
      final readiness = await engine.prepare();
      if (session != _session) return;
      if (readiness != SpeechReadiness.ready) {
        _problem = readiness == SpeechReadiness.permissionDenied
            ? VoiceInputProblem.permissionDenied
            : VoiceInputProblem.unavailable;
        _setStatus(VoiceInputStatus.idle);
        return;
      }
    } catch (error) {
      debugPrint('Voice input is unavailable: $error');
      if (session != _session) return;
      _problem = VoiceInputProblem.unavailable;
      _setStatus(VoiceInputStatus.idle);
      return;
    }

    final opened = _opened = Completer<void>();
    var ended = false;
    try {
      await engine.start(
        VoiceEngineEvents(
          onWords: (words) {
            if (session == _session) _onWords(words);
          },
          onSpeech: () {
            if (session == _session) _onSpeech();
          },
          onStopped: () {
            ended = true;
            if (session == _session) _finish(automatic: true);
          },
          onError: (error) {
            if (session == _session) _fail(error);
          },
        ),
      );
    } catch (error) {
      opened.complete();
      _opened = null;
      if (session != _session) return;
      debugPrint('Voice input could not start: $error');
      _session++;
      // It may have failed with the microphone already open.
      await _close(_cancelEngine);
      _problem = VoiceInputProblem.failed;
      _setStatus(VoiceInputStatus.idle);
      return;
    }
    opened.complete();
    _opened = null;
    // When cancelled in the meantime, cancel() closes the microphone.
    if (session != _session) return;
    _setStatus(VoiceInputStatus.listening);
    if (ended) {
      await _finish(automatic: true);
      return;
    }
    _maxTimer = Timer(maxDuration, () => _finish(automatic: true));
    _restartQuietTimer();
  }

  /// Ends the session as the user asked and hands over what was said.
  Future<void> stop() => _status == VoiceInputStatus.starting
      ? cancel()
      : _finish(automatic: false);

  /// Closes the microphone and drops the session: [onFinished] is not called.
  /// Words that were already reported stay where they are.
  Future<void> cancel() async {
    switch (_status) {
      case VoiceInputStatus.idle:
        return;
      case VoiceInputStatus.stopping:
        _session++;
        return _closing;
      case VoiceInputStatus.starting when _opened == null:
        // Only the permission was asked for; start() goes no further.
        _session++;
        _setStatus(VoiceInputStatus.idle);
        return;
      case VoiceInputStatus.starting:
      case VoiceInputStatus.listening:
        _session++;
        await _close(_cancelEngine);
        _setStatus(VoiceInputStatus.idle);
      case VoiceInputStatus.processing:
        _session++;
        _setStatus(VoiceInputStatus.idle);
        await _cancelEngine();
    }
  }

  void _onWords(String words) {
    if (words == _words || words.trim().isEmpty) return;
    _words = words;
    _onSpeech();
    onWords(words);
  }

  void _onSpeech() {
    _heardSpeech = true;
    if (_status == VoiceInputStatus.listening) _restartQuietTimer();
  }

  /// Waits for silence, or for the first word if there was none yet.
  void _restartQuietTimer() {
    _quietTimer?.cancel();
    _quietTimer = Timer(
      _heardSpeech ? silenceTimeout : noSpeechTimeout,
      () => _finish(automatic: true),
    );
  }

  Future<void> _finish({required bool automatic}) async {
    if (_status != VoiceInputStatus.listening) return;
    final session = _session;
    final engine = _engine;
    await _close(engine.stop);
    if (session != _session) {
      // cancel() was called while the microphone was closing.
      _setStatus(VoiceInputStatus.idle);
      await _cancelEngine();
      return;
    }

    _setStatus(VoiceInputStatus.processing);
    String words;
    try {
      words = await engine.result(silent: automatic && !_heardSpeech);
    } catch (error) {
      debugPrint('Could not transcribe the voice input: $error');
      if (session != _session) return;
      _problem = VoiceInputProblem.transcriptionFailed;
      _setStatus(VoiceInputStatus.idle);
      return;
    }
    if (session != _session) return;

    if (words.trim().isEmpty) words = _words;
    if (words.trim().isEmpty) {
      if (automatic) _problem = VoiceInputProblem.nothingHeard;
      _setStatus(VoiceInputStatus.idle);
      return;
    }
    _setStatus(VoiceInputStatus.idle);
    onWords(words);
    onFinished(words);
  }

  Future<void> _fail(Object error) async {
    // Once it is closing, result() tells how it went.
    if (_status != VoiceInputStatus.starting &&
        _status != VoiceInputStatus.listening) {
      return;
    }
    debugPrint('Voice input failed: $error');
    _session++;
    await _close(_cancelEngine);
    _problem = VoiceInputProblem.failed;
    _setStatus(VoiceInputStatus.idle);
  }

  /// Closes the microphone with [close]. [isListening] is true until then.
  Future<void> _close(Future<void> Function() close) {
    _quietTimer?.cancel();
    _maxTimer?.cancel();
    _setStatus(VoiceInputStatus.stopping);
    return _closing = () async {
      try {
        await close();
      } catch (error) {
        debugPrint('Could not stop voice input normally: $error');
        await _cancelEngine();
      }
    }();
  }

  /// Cancels the engine, again after it finished opening if it was busy with
  /// that, because it may have opened the microphone after the first try.
  Future<void> _cancelEngine() async {
    final engine = _engine;
    final opened = _opened;
    try {
      await engine.cancel();
      if (opened != null) {
        await opened.future;
        await engine.cancel();
      }
    } catch (error) {
      debugPrint('Could not cancel voice input: $error');
    }
  }

  void _setStatus(VoiceInputStatus status) {
    _status = status;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(
      cancel().whenComplete(() async {
        await deviceEngine.dispose();
        await whisperEngine.dispose();
      }),
    );
    super.dispose();
  }
}
