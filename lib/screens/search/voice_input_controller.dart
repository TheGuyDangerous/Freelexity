import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../services/voice_input/voice_engine.dart';
import 'voice_input_progress.dart';
import 'voice_input_status.dart';
import 'voice_session.dart';

export 'voice_input_status.dart';

class VoiceInputController extends VoiceInputProgress {
  final VoiceEngine deviceEngine;
  final VoiceEngine whisperEngine;
  final ValueChanged<String> onWords;
  final ValueChanged<String> onFinished;

  bool useWhisper = false;
  VoiceSession? _session;

  VoiceInputController({
    required this.deviceEngine,
    required this.whisperEngine,
    required this.onWords,
    required this.onFinished,
  });

  Future<void> start() async {
    if (isDisposed || status != VoiceInputStatus.idle) return;
    _session?.isOver = true;
    final session = _session = VoiceSession(
      engine: useWhisper ? whisperEngine : deviceEngine,
      onWords: onWords,
      onStopped: () => _finish(automatic: true),
      onFailed: _drop,
    );
    show(VoiceInputStatus.starting);
    await session.prepare();
    if (session.isOver) return;
    if (session.problem != null) {
      return show(VoiceInputStatus.idle, problem: session.problem);
    }
    await session.open();
    if (session.isOver) return;
    if (session.problem != null) return _drop();
    show(VoiceInputStatus.listening);
    if (session.hasStopped) return _finish(automatic: true);
    session.timers.start();
  }

  Future<void> stop() => status == VoiceInputStatus.starting
      ? cancel()
      : _finish(automatic: false);

  Future<void> cancel() async {
    if (status == VoiceInputStatus.idle) return;
    final session = _session!..isOver = true;
    if (status == VoiceInputStatus.stopping) return session.microphone.closing;
    if (session.microphone.isOpen) return _drop();
    show(VoiceInputStatus.idle);
    if (session.microphone.closing != null) await session.microphone.cancel();
  }

  Future<void> _drop() async {
    final session = _session!..isOver = true;
    show(VoiceInputStatus.stopping);
    await session.drop();
    show(VoiceInputStatus.idle, problem: session.problem);
  }

  Future<void> _finish({required bool automatic}) async {
    if (status != VoiceInputStatus.listening) return;
    final session = _session!;
    show(VoiceInputStatus.stopping);
    await session.stop();
    if (session.isOver) {
      show(VoiceInputStatus.idle);
      return session.microphone.cancel();
    }
    show(VoiceInputStatus.processing);
    final words = await session.result(automatic: automatic);
    if (session.isOver) return;
    show(VoiceInputStatus.idle, problem: session.problem);
    if (words.isEmpty) return;
    onWords(words);
    onFinished(words);
  }

  @override
  void dispose() {
    super.dispose();
    unawaited(cancel().whenComplete(_freeEngines));
  }

  Future<void> _freeEngines() async {
    await deviceEngine.dispose();
    await whisperEngine.dispose();
  }
}
