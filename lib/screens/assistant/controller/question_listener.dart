import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../models/voice_assistant_error.dart';
import '../../../models/voice_assistant_models.dart';
import '../../../services/voice_assistant/listening/speech_input.dart';
import 'assistant_progress.dart';

class QuestionListener {
  final AssistantProgress _progress;
  final SpeechInput _speechInput;
  final VoidCallback onEnd;

  QuestionListener(this._progress, this._speechInput, {required this.onEnd});

  Future<void> listen(int session) async {
    final problem = await _findProblem();
    if (!_progress.isCurrent(session)) return;
    if (problem != null) {
      _progress.showError(problem);
      return;
    }
    _progress.show(VoiceAssistantStatus.listening);
    try {
      await _speechInput.start(_callbacks(session));
    } catch (e) {
      if (!_progress.isListening(session)) return;
      await cancel();
      _progress.showError(VoiceAssistantErrorKind.speechFailed);
    }
  }

  Future<VoiceAssistantErrorKind?> _findProblem() async {
    try {
      return switch (await _speechInput.prepare()) {
        SpeechReadiness.ready => null,
        SpeechReadiness.permissionDenied =>
          VoiceAssistantErrorKind.permissionDenied,
        SpeechReadiness.unavailable =>
          VoiceAssistantErrorKind.speechUnavailable,
      };
    } catch (e) {
      return VoiceAssistantErrorKind.speechUnavailable;
    }
  }

  SpeechInputCallbacks _callbacks(int session) {
    void whileListening(VoidCallback action) {
      if (_progress.isListening(session)) action();
    }

    return SpeechInputCallbacks(
      onWords: (words) => whileListening(() => _progress.showWords(words)),
      onLevel: (level) => whileListening(() => _progress.showLevel(level)),
      onEnd: () => whileListening(onEnd),
      onError: (error) => whileListening(() => _onError(error)),
    );
  }

  void _onError(SpeechInputException error) {
    final kind = _kindOf(error);
    if (kind == VoiceAssistantErrorKind.noSpeech &&
        _progress.transcript.trim().isNotEmpty) {
      onEnd();
      return;
    }
    unawaited(cancel());
    _progress.showError(kind);
  }

  Future<String?> finish(int session) async {
    String words;
    try {
      words = await _speechInput.stop();
    } catch (e) {
      if (_progress.isCurrent(session)) _progress.showError(_kindOf(e));
      return null;
    }
    if (!_progress.isCurrent(session)) return null;
    if (words.trim().isEmpty) words = _progress.transcript;
    if (words.trim().isNotEmpty) return words.trim();
    _progress.showError(VoiceAssistantErrorKind.noSpeech);
    return null;
  }

  VoiceAssistantErrorKind _kindOf(Object error) =>
      error is SpeechInputException &&
          error.kind == SpeechInputErrorKind.noSpeech
      ? VoiceAssistantErrorKind.noSpeech
      : VoiceAssistantErrorKind.speechFailed;

  Future<void> cancel() async {
    try {
      await _speechInput.cancel();
    } catch (e) {
      debugPrint('Voice assistant could not release the microphone: $e');
    }
  }
}
