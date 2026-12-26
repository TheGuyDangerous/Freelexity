import 'package:flutter/foundation.dart';

import 'voice_input_status.dart';

class VoiceInputProgress extends ChangeNotifier {
  VoiceInputStatus _status = VoiceInputStatus.idle;
  VoiceInputProblem? _problem;
  bool _disposed = false;

  VoiceInputStatus get status => _status;
  VoiceInputProblem? get problem => _problem;
  bool get isDisposed => _disposed;
  bool get isProcessing => _status == VoiceInputStatus.processing;
  bool get isListening => switch (_status) {
    VoiceInputStatus.starting ||
    VoiceInputStatus.listening ||
    VoiceInputStatus.stopping => true,
    VoiceInputStatus.idle || VoiceInputStatus.processing => false,
  };

  void show(VoiceInputStatus status, {VoiceInputProblem? problem}) {
    _status = status;
    _problem = problem;
    _notify();
  }

  void clearProblem() {
    if (_problem == null) return;
    _problem = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
