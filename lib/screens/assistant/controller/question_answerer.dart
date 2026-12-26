import 'package:flutter/foundation.dart';

import '../../../models/voice_answer.dart';
import '../../../models/voice_assistant_error.dart';
import '../../../models/voice_assistant_models.dart';
import '../../../services/search/direct/needs_no_search.dart';
import '../../../services/voice_assistant/answer_engine.dart';
import '../../../utils/spoken_text.dart';
import 'assistant_progress.dart';

class QuestionAnswerer {
  final AssistantProgress _progress;
  final AnswerEngine _engine;

  QuestionAnswerer(this._progress, this._engine);

  Future<VoiceAnswer?> answer(int session, String question) async {
    _progress.show(
      VoiceAssistantStatus.processing,
      step: ProcessingStep.searching,
      transcript: question,
    );
    final sources = await _run(
      session,
      () => _engine.search(
        question,
        isCancelled: () => !_progress.isCurrent(session),
      ),
    );
    if (sources == null) return null;
    if (sources.isEmpty && !needsNoSearch(question)) {
      _progress.showError(VoiceAssistantErrorKind.noResults);
      return null;
    }

    _progress.show(
      VoiceAssistantStatus.processing,
      step: ProcessingStep.summarizing,
    );
    final summary = await _run(
      session,
      () => _engine.summarize(question, sources),
    );
    if (summary == null) return null;
    if (summary.trim().isEmpty) {
      _progress.showError(VoiceAssistantErrorKind.searchFailed);
      return null;
    }
    return VoiceAnswer(
      query: question,
      summary: summary.trim(),
      spokenText: toSpokenText(summary.trim()),
      sources: List.unmodifiable(sources),
    );
  }

  Future<T?> _run<T>(int session, Future<T> Function() step) async {
    void fail(VoiceAssistantErrorKind kind, [String? message]) {
      if (_progress.isCurrent(session)) _progress.showError(kind, message);
    }

    try {
      final result = await step();
      if (_progress.isCurrent(session)) return result;
    } on AnswerEngineNotConfiguredException catch (e) {
      fail(VoiceAssistantErrorKind.notConfigured, e.message);
    } on AnswerEngineCheckException catch (e) {
      fail(VoiceAssistantErrorKind.checkNeeded, e.message);
    } on AnswerEngineException catch (e) {
      fail(VoiceAssistantErrorKind.searchFailed, e.message);
    } catch (e) {
      debugPrint('Voice assistant could not answer: $e');
      fail(VoiceAssistantErrorKind.searchFailed);
    }
    return null;
  }
}
