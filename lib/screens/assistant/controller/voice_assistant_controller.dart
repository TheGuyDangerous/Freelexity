import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../models/voice_assistant_models.dart';
import '../../../services/voice_assistant/answer_engine.dart';
import '../../../services/voice_assistant/listening/speech_input.dart';
import '../../../services/voice_assistant/speaking/speech_output.dart';
import 'answer_speaker.dart';
import 'assistant_progress.dart';
import 'question_answerer.dart';
import 'question_listener.dart';
import '../../../models/voice_answer.dart';

class VoiceAssistantController extends AssistantProgress {
  final Future<void> Function(VoiceAnswer answer)? _saveAnswer;
  final AnswerSpeaker _speaker;
  late final QuestionListener _listener;
  late final QuestionAnswerer _answerer;

  VoiceAssistantController({
    required SpeechInput speechInput,
    required AnswerEngine answerEngine,
    required SpeechOutput speechOutput,
    this._saveAnswer,
  }) : _speaker = AnswerSpeaker(speechOutput) {
    _listener = QuestionListener(this, speechInput, onEnd: finishListening);
    _answerer = QuestionAnswerer(this, answerEngine);
  }

  Future<void> toggle() => switch (status) {
    VoiceAssistantStatus.idle || VoiceAssistantStatus.error => startListening(),
    VoiceAssistantStatus.listening => finishListening(),
    VoiceAssistantStatus.processing => cancel(),
    VoiceAssistantStatus.responding => stopSpeaking(),
  };

  Future<void> startListening() async {
    if (isDisposed || isStarting || _usesMicrophone(status)) return;
    final wasSpeaking = status == VoiceAssistantStatus.responding;
    endSession();
    final current = session;
    showStarting();
    if (wasSpeaking) await _speaker.stop();
    if (isCurrent(current)) await _listener.listen(current);
  }

  Future<void> finishListening() async {
    if (status != VoiceAssistantStatus.listening) return;
    final current = session;
    show(VoiceAssistantStatus.processing, step: ProcessingStep.transcribing);
    final question = await _listener.finish(current);
    if (question == null) return;
    final answer = await _answerer.answer(current, question);
    if (answer == null) return;
    showAnswer(answer);
    unawaited(_save(answer));
    await _speaker.speak(answer.spokenText);
    if (isCurrent(current)) show(VoiceAssistantStatus.idle);
  }

  Future<void> stopSpeaking() async {
    if (status != VoiceAssistantStatus.responding) return;
    endSession();
    show(VoiceAssistantStatus.idle);
    await _speaker.stop();
  }

  Future<void> cancel() async {
    if (status == VoiceAssistantStatus.responding) return stopSpeaking();
    final usedMicrophone = isStarting || _usesMicrophone(status);
    endSession();
    show(VoiceAssistantStatus.idle, transcript: '');
    if (usedMicrophone) await _listener.cancel();
  }

  bool _usesMicrophone(VoiceAssistantStatus status) =>
      status == VoiceAssistantStatus.listening ||
      status == VoiceAssistantStatus.processing;

  Future<void> _save(VoiceAnswer answer) async {
    try {
      await _saveAnswer?.call(answer);
    } catch (e) {
      debugPrint('Voice assistant could not save the answer: $e');
    }
  }

  @override
  void dispose() {
    super.dispose();
    unawaited(cancel());
  }
}
