import 'package:flutter/foundation.dart';
import 'package:llamadart/llamadart.dart';

import '../prompt/small_model_prompt.dart';
import 'local_llm_runtime.dart';

class LlamadartRuntime implements LocalLlmRuntime {
  LlamaEngine? _engine;

  @override
  Future<void> load(String modelPath, {required int contextSize}) async {
    await unload();
    _engine = await LlamaEngine.load(
      LlamaModel(ModelSource.path(modelPath)),
      params: ModelParams(contextSize: contextSize),
    );
  }

  @override
  Future<LocalLlmReply> generate({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
    String? grammar,
    ValueChanged<String>? onText,
  }) async {
    final engine = _engine;
    if (engine == null) {
      throw StateError('No model is loaded.');
    }
    final chunks = engine.create(
      [
        LlamaChatMessage.fromText(role: LlamaChatRole.system, text: system),
        LlamaChatMessage.fromText(role: LlamaChatRole.user, text: user),
      ],
      params: GenerationParams(
        maxTokens: maxTokens,
        temp: temperature,
        penalty: 1.05,
        grammar: grammar,
        stopSequences: closingHeadings,
        streamBatchTokenThreshold: 1,
      ),
      enableThinking: false,
    );
    final text = StringBuffer();
    LlamaGenerationUsage? usage;
    var isCutOff = false;
    await for (final chunk in chunks) {
      usage = chunk.usage ?? usage;
      isCutOff = isCutOff || chunk.finishReason == LlamaFinishReason.length;
      final piece = chunk.choices.firstOrNull?.delta.content ?? '';
      if (piece.isEmpty) continue;
      text.write(piece);
      onText?.call('$text');
    }
    return LocalLlmReply(
      '$text',
      completionTokens: usage?.completionTokens,
      generationTime: generationTime(usage?.duration, usage?.timeToFirstToken),
      isCutOff: isCutOff,
    );
  }

  static Duration? generationTime(Duration? total, Duration? firstToken) {
    if (total == null) return null;
    if (firstToken == null || firstToken >= total) return total;
    return total - firstToken;
  }

  @override
  void stop() => _engine?.cancelGeneration();

  @override
  Future<void> unload() async {
    final engine = _engine;
    _engine = null;
    await engine?.dispose();
  }
}
