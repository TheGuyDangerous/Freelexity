import 'package:flutter/foundation.dart';

import '../../../models/voice_answer.dart';
import '../../../models/voice_assistant_error.dart';
import '../../../models/voice_assistant_models.dart';

class AssistantProgress extends ChangeNotifier {
  VoiceAssistantStatus _status = VoiceAssistantStatus.idle;
  ProcessingStep? _processingStep;
  VoiceAssistantError? _error;
  VoiceAnswer? _answer;
  String _transcript = '';
  double _level = 0;

  int _session = 0;
  bool _starting = false;
  bool _disposed = false;

  VoiceAssistantStatus get status => _status;
  ProcessingStep? get processingStep => _processingStep;
  VoiceAssistantError? get error => _error;
  VoiceAnswer? get answer => _answer;
  String get transcript => _transcript;
  double get level => _level;

  int get session => _session;
  bool get isStarting => _starting;
  bool get isDisposed => _disposed;

  bool isCurrent(int session) => !_disposed && session == _session;

  bool isListening(int session) =>
      isCurrent(session) && _status == VoiceAssistantStatus.listening;

  void endSession() => _session++;

  void show(
    VoiceAssistantStatus status, {
    ProcessingStep? step,
    VoiceAssistantError? error,
    String? transcript,
  }) {
    _status = status;
    _processingStep = step;
    _error = error;
    _transcript = transcript ?? _transcript;
    _level = 0;
    _starting = false;
    _notify();
  }

  void showStarting() {
    _status = VoiceAssistantStatus.idle;
    _error = null;
    _answer = null;
    _transcript = '';
    _starting = true;
    _notify();
  }

  void showWords(String words) {
    if (words == _transcript) return;
    _transcript = words;
    _notify();
  }

  void showLevel(double level) {
    final clamped = level.isNaN ? 0.0 : level.clamp(0.0, 1.0);
    if (clamped == _level) return;
    _level = clamped;
    _notify();
  }

  void showAnswer(VoiceAnswer answer) {
    _answer = answer;
    show(VoiceAssistantStatus.responding);
  }

  void showError(VoiceAssistantErrorKind kind, [String? message]) {
    final text = message ?? VoiceAssistantError.defaultMessage(kind);
    show(VoiceAssistantStatus.error, error: VoiceAssistantError(kind, text));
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
