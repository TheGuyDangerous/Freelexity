import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/voice_assistant_models.dart';
import '../../services/voice_assistant/answer_engine.dart';
import '../../services/voice_assistant/speech_input.dart';
import '../../services/voice_assistant/speech_output.dart';
import '../../utils/spoken_text.dart';

/// Drives the assistant overlay: listen -> search -> summarise -> speak.
///
/// ```text
///  idle/error --startListening--> listening --finishListening--> processing
///  processing (transcribing -> searching -> summarizing) --> responding
///  responding --spoken or stopSpeaking--> idle (answer kept)
///  any state --cancel--> idle;  failures --> error
/// ```
///
/// Every run gets a session number. [cancel], [stopSpeaking] and a new
/// [startListening] bump it, so results that arrive late from an abandoned
/// run are dropped instead of changing the state.
class VoiceAssistantController extends ChangeNotifier {
  VoiceAssistantController({
    required SpeechInput speechInput,
    required AnswerEngine answerEngine,
    required SpeechOutput speechOutput,
    Future<void> Function(VoiceAnswer answer)? saveAnswer,
  })  : _speechInput = speechInput,
        _answerEngine = answerEngine,
        _speechOutput = speechOutput,
        _saveAnswer = saveAnswer;

  final SpeechInput _speechInput;
  final AnswerEngine _answerEngine;
  final SpeechOutput _speechOutput;

  /// Keeps every answer, for the Library's history.
  final Future<void> Function(VoiceAnswer answer)? _saveAnswer;

  VoiceAssistantStatus _status = VoiceAssistantStatus.idle;
  ProcessingStep? _processingStep;
  String _transcript = '';
  double _level = 0;
  VoiceAnswer? _answer;
  VoiceAssistantError? _error;

  int _session = 0;
  bool _starting = false;
  bool _disposed = false;

  VoiceAssistantStatus get status => _status;

  /// Set while [status] is [VoiceAssistantStatus.processing].
  ProcessingStep? get processingStep => _processingStep;

  /// What the user said (partial while listening, final afterwards).
  String get transcript => _transcript;

  /// Input loudness from 0 to 1 while listening, 0 otherwise.
  double get level => _level;

  /// The latest answer. It stays after it has been spoken so the answer card
  /// can keep showing it.
  VoiceAnswer? get answer => _answer;

  /// Set while [status] is [VoiceAssistantStatus.error].
  VoiceAssistantError? get error => _error;

  /// Opens the microphone. Does nothing while a run is already going.
  Future<void> startListening() async {
    if (_disposed || _starting) return;
    if (_status == VoiceAssistantStatus.listening ||
        _status == VoiceAssistantStatus.processing) {
      return;
    }
    final wasResponding = _status == VoiceAssistantStatus.responding;
    final session = ++_session;
    _starting = true;
    _status = VoiceAssistantStatus.idle;
    _answer = null;
    _error = null;
    _transcript = '';
    _level = 0;
    _notify();
    if (wasResponding) await _quietly(_speechOutput.stop, 'stop speaking');
    if (!_isCurrent(session)) return;

    final SpeechReadiness readiness;
    try {
      readiness = await _speechInput.prepare();
    } catch (e) {
      if (!_isCurrent(session)) return;
      _starting = false;
      _fail(VoiceAssistantErrorKind.speechUnavailable);
      return;
    }
    if (!_isCurrent(session)) return;
    _starting = false;
    switch (readiness) {
      case SpeechReadiness.permissionDenied:
        _fail(VoiceAssistantErrorKind.permissionDenied);
        return;
      case SpeechReadiness.unavailable:
        _fail(VoiceAssistantErrorKind.speechUnavailable);
        return;
      case SpeechReadiness.ready:
        break;
    }

    _status = VoiceAssistantStatus.listening;
    _notify();
    try {
      await _speechInput.start(SpeechInputCallbacks(
        onWords: (words) => _onWords(session, words),
        onLevel: (level) => _onLevel(session, level),
        onEnd: () {
          if (_isListening(session)) finishListening();
        },
        onError: (error) => _onInputError(session, error),
      ));
    } catch (e) {
      if (!_isListening(session)) return;
      await _quietly(_speechInput.cancel, 'release the microphone');
      _fail(VoiceAssistantErrorKind.speechFailed);
    }
  }

  /// The user is done talking: get the final words and answer them.
  Future<void> finishListening() async {
    if (_status != VoiceAssistantStatus.listening) return;
    final session = _session;
    _status = VoiceAssistantStatus.processing;
    _processingStep = ProcessingStep.transcribing;
    _level = 0;
    _notify();

    String words;
    try {
      words = await _speechInput.stop();
    } on SpeechInputException catch (e) {
      if (!_isCurrent(session)) return;
      _fail(_kindFor(e));
      return;
    } catch (e) {
      if (!_isCurrent(session)) return;
      _fail(VoiceAssistantErrorKind.speechFailed);
      return;
    }
    if (!_isCurrent(session)) return;

    final query = (words.trim().isNotEmpty ? words : _transcript).trim();
    if (query.isEmpty) {
      _fail(VoiceAssistantErrorKind.noSpeech);
      return;
    }
    _transcript = query;
    await _answerQuery(session, query);
  }

  /// Stops reading the answer out loud; the answer stays on screen.
  Future<void> stopSpeaking() async {
    if (_status != VoiceAssistantStatus.responding) return;
    _session++;
    _status = VoiceAssistantStatus.idle;
    _notify();
    await _quietly(_speechOutput.stop, 'stop speaking');
  }

  /// Abandons whatever is running and goes back to idle. An answer that was
  /// already complete stays; a half-heard question is dropped.
  Future<void> cancel() async {
    final previous = _status;
    final wasStarting = _starting;
    _session++;
    _starting = false;
    _status = VoiceAssistantStatus.idle;
    _processingStep = null;
    _level = 0;
    _error = null;
    if (previous != VoiceAssistantStatus.responding) _transcript = '';
    _notify();
    if (previous == VoiceAssistantStatus.listening ||
        previous == VoiceAssistantStatus.processing ||
        wasStarting) {
      await _quietly(_speechInput.cancel, 'release the microphone');
    }
    if (previous == VoiceAssistantStatus.responding) {
      await _quietly(_speechOutput.stop, 'stop speaking');
    }
  }

  /// What a tap on the voice circle does in each state.
  Future<void> toggle() {
    switch (_status) {
      case VoiceAssistantStatus.idle:
      case VoiceAssistantStatus.error:
        return startListening();
      case VoiceAssistantStatus.listening:
        return finishListening();
      case VoiceAssistantStatus.processing:
        return cancel();
      case VoiceAssistantStatus.responding:
        return stopSpeaking();
    }
  }

  Future<void> _answerQuery(int session, String query) async {
    _processingStep = ProcessingStep.searching;
    _notify();

    final List<AnswerSource> sources;
    try {
      sources = await _answerEngine.search(query);
    } on AnswerEngineNotConfiguredException catch (e) {
      if (_isCurrent(session)) {
        _fail(VoiceAssistantErrorKind.notConfigured, e.message);
      }
      return;
    } on AnswerEngineException catch (e) {
      if (_isCurrent(session)) {
        _fail(VoiceAssistantErrorKind.searchFailed, e.message);
      }
      return;
    } catch (e) {
      debugPrint('Voice assistant search failed: $e');
      if (_isCurrent(session)) _fail(VoiceAssistantErrorKind.searchFailed);
      return;
    }
    if (!_isCurrent(session)) return;
    if (sources.isEmpty) {
      _fail(VoiceAssistantErrorKind.noResults);
      return;
    }

    _processingStep = ProcessingStep.summarizing;
    _notify();
    String summary;
    try {
      summary = (await _answerEngine.summarize(query, sources)).trim();
    } on AnswerEngineNotConfiguredException catch (e) {
      if (_isCurrent(session)) {
        _fail(VoiceAssistantErrorKind.notConfigured, e.message);
      }
      return;
    } on AnswerEngineException catch (e) {
      if (_isCurrent(session)) {
        _fail(VoiceAssistantErrorKind.searchFailed, e.message);
      }
      return;
    } catch (e) {
      debugPrint('Voice assistant summary failed: $e');
      if (_isCurrent(session)) _fail(VoiceAssistantErrorKind.searchFailed);
      return;
    }
    if (!_isCurrent(session)) return;
    if (summary.isEmpty) {
      _fail(VoiceAssistantErrorKind.searchFailed);
      return;
    }

    final answer = VoiceAnswer(
      query: query,
      summary: summary,
      spokenText: toSpokenText(summary),
      sources: List.unmodifiable(sources),
    );
    _answer = answer;
    _status = VoiceAssistantStatus.responding;
    _processingStep = null;
    _notify();
    // Saved before it is read out, so closing the overlay does not lose it.
    unawaited(_save(answer));

    try {
      await _speechOutput.speak(answer.spokenText);
    } catch (e) {
      // The answer is on screen even if it cannot be spoken.
      debugPrint('Voice assistant could not speak the answer: $e');
    }
    if (!_isCurrent(session)) return;
    _status = VoiceAssistantStatus.idle;
    _notify();
  }

  Future<void> _save(VoiceAnswer answer) async {
    final save = _saveAnswer;
    if (save == null) return;
    try {
      await save(answer);
    } catch (e) {
      debugPrint('Voice assistant could not save the answer: $e');
    }
  }

  void _onWords(int session, String words) {
    if (!_isListening(session) || words == _transcript) return;
    _transcript = words;
    _notify();
  }

  void _onLevel(int session, double level) {
    if (!_isListening(session)) return;
    final clamped = level.isNaN ? 0.0 : level.clamp(0.0, 1.0);
    if (clamped == _level) return;
    _level = clamped;
    _notify();
  }

  void _onInputError(int session, SpeechInputException error) {
    if (!_isListening(session)) return;
    if (error.kind == SpeechInputErrorKind.noSpeech &&
        _transcript.trim().isNotEmpty) {
      // The recogniser timed out after hearing something: answer that.
      finishListening();
      return;
    }
    unawaited(_quietly(_speechInput.cancel, 'release the microphone'));
    _fail(_kindFor(error));
  }

  VoiceAssistantErrorKind _kindFor(SpeechInputException error) =>
      error.kind == SpeechInputErrorKind.noSpeech
          ? VoiceAssistantErrorKind.noSpeech
          : VoiceAssistantErrorKind.speechFailed;

  void _fail(VoiceAssistantErrorKind kind, [String? message]) {
    _status = VoiceAssistantStatus.error;
    _processingStep = null;
    _level = 0;
    _error = VoiceAssistantError(
        kind, message ?? VoiceAssistantError.defaultMessage(kind));
    _notify();
  }

  /// Runs a mic or voice clean-up step. A plugin that fails to stop must not
  /// leave the assistant stuck (or the overlay unable to close), so its error
  /// is only logged.
  Future<void> _quietly(Future<void> Function() step, String what) async {
    try {
      await step();
    } catch (e) {
      debugPrint('Voice assistant could not $what: $e');
    }
  }

  bool _isCurrent(int session) => !_disposed && session == _session;

  bool _isListening(int session) =>
      _isCurrent(session) && _status == VoiceAssistantStatus.listening;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    final previous = _status;
    _disposed = true;
    _session++;
    if (previous == VoiceAssistantStatus.listening ||
        previous == VoiceAssistantStatus.processing ||
        _starting) {
      unawaited(_quietly(_speechInput.cancel, 'release the microphone'));
    }
    if (previous == VoiceAssistantStatus.responding) {
      unawaited(_quietly(_speechOutput.stop, 'stop speaking'));
    }
    super.dispose();
  }
}
