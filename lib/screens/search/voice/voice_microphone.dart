import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../services/voice_input/voice_engine.dart';

class VoiceMicrophone {
  final VoiceEngine _engine;

  bool _opened = false;
  Completer<void>? _opening;
  Future<void>? _closing;

  VoiceMicrophone(this._engine);

  bool get isOpen => _opened && _closing == null;
  Future<void>? get closing => _closing;

  Future<void> open(VoiceEngineEvents events) async {
    final opening = _opening = Completer<void>();
    _opened = true;
    try {
      await _engine.start(events);
    } finally {
      opening.complete();
      _opening = null;
    }
  }

  Future<void> stop() => _closing = _close(_engine.stop);

  Future<void> drop() => _closing = _close(cancel);

  Future<void> _close(Future<void> Function() close) async {
    try {
      await close();
    } catch (error) {
      debugPrint('Could not stop voice input normally: $error');
      await cancel();
    }
  }

  Future<void> cancel() async {
    final opening = _opening;
    try {
      await _engine.cancel();
      if (opening == null) return;
      await opening.future;
      await _engine.cancel();
    } catch (error) {
      debugPrint('Could not cancel voice input: $error');
    }
  }
}
