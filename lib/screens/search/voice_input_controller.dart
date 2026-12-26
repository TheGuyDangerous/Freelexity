import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../services/voice_input/voice_engine.dart';

enum VoiceInputStatus { idle, starting, listening, stopping, processing }

enum VoiceInputProblem {
  permissionDenied,
  unavailable,
  nothingHeard,
  failed,
  transcriptionFailed,
}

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

  final ValueChanged<String> onWords;

  final ValueChanged<String> onFinished;

  final Duration silenceTimeout;
  final Duration noSpeechTimeout;
  final Duration maxDuration;

  bool useWhisper = false;

  VoiceInputStatus _status = VoiceInputStatus.idle;
  VoiceInputProblem? _problem;

  late VoiceEngine _engine;

  int _session = 0;
  String _words = '';
  bool _heardSpeech = false;

  Completer<void>? _opened;

  Future<void>? _closing;
  Timer? _quietTimer;
  Timer? _maxTimer;
  bool _disposed = false;

  VoiceInputStatus get status => _status;

  bool get isListening => switch (_status) {
    VoiceInputStatus.starting ||
    VoiceInputStatus.listening ||
    VoiceInputStatus.stopping => true,
    VoiceInputStatus.idle || VoiceInputStatus.processing => false,
  };

  bool get isProcessing => _status == VoiceInputStatus.processing;

  VoiceInputProblem? get problem => _problem;

  void clearProblem() {
    if (_problem == null) return;
    _problem = null;
    _notify();
  }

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
      await _close(_cancelEngine);
      _problem = VoiceInputProblem.failed;
      _setStatus(VoiceInputStatus.idle);
      return;
    }
    opened.complete();
    _opened = null;
    if (session != _session) return;
    _setStatus(VoiceInputStatus.listening);
    if (ended) {
      await _finish(automatic: true);
      return;
    }
    _maxTimer = Timer(maxDuration, () => _finish(automatic: true));
    _restartQuietTimer();
  }

  Future<void> stop() => _status == VoiceInputStatus.starting
      ? cancel()
      : _finish(automatic: false);

  Future<void> cancel() async {
    switch (_status) {
      case VoiceInputStatus.idle:
        return;
      case VoiceInputStatus.stopping:
        _session++;
        return _closing;
      case VoiceInputStatus.starting when _opened == null:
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
