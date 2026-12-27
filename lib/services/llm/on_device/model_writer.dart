import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
import '../prompt/cut_off_answer.dart';
import '../summarization_provider.dart';
import 'local_llm_runtime.dart';
import 'model_loader.dart';
import 'speed/model_speed_recorder.dart';

class AnswerStoppedException implements Exception {
  const AnswerStoppedException();
}

class ModelWriter {
  final ModelSpeedRecorder _speed;
  final VoidCallback _onChanged;
  LocalLlmRuntime? _writing;
  int _turn = 0;

  ModelWriter(this._speed, this._onChanged);

  bool get isWriting => _writing != null;

  int get turn => _turn;

  void stop() {
    _turn++;
    _writing?.stop();
  }

  void checkTurn(int turn) {
    if (turn != _turn) throw const AnswerStoppedException();
  }

  Future<String> write(
    LocalLlmRuntime runtime,
    int turn,
    String modelPath,
    Future<LocalLlmReply> Function() generate,
  ) async {
    checkTurn(turn);
    _show(runtime);
    try {
      final stopwatch = Stopwatch()..start();
      final reply = await generate();
      checkTurn(turn);
      unawaited(_speed.record(modelPath, reply, stopwatch.elapsed));
      return reply.isCutOff ? endAtLastSentence(reply.text) : reply.text;
    } on AnswerStoppedException {
      rethrow;
    } catch (e) {
      checkTurn(turn);
      final reason = describeRuntimeError(e);
      throw SummarizationException(L10n.current.onDeviceFailed(reason));
    } finally {
      _show(null);
    }
  }

  void _show(LocalLlmRuntime? runtime) {
    _writing = runtime;
    _onChanged();
  }
}
