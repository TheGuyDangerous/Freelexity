import 'package:llamadart/llamadart.dart';

import 'local_llm_runtime.dart';

/// Runs GGUF models in-process with llama.cpp through the llamadart plugin.
///
/// llamadart's build hook bundles prebuilt llama.cpp libraries for Android
/// arm64 and x64 (see `hooks.user_defines` in pubspec.yaml). 32-bit ARM
/// devices get no library, so [load] fails there with an error the host
/// reports to the user.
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
  }) async {
    final engine = _engine;
    if (engine == null) {
      throw StateError('No model is loaded.');
    }
    final completion = await engine
        .create(
          [
            LlamaChatMessage.fromText(role: LlamaChatRole.system, text: system),
            LlamaChatMessage.fromText(role: LlamaChatRole.user, text: user),
          ],
          params: GenerationParams(maxTokens: maxTokens, temp: temperature),
          enableThinking: false,
        )
        .collect();
    final usage = completion.usage;
    return LocalLlmReply(
      completion.text,
      completionTokens: usage?.completionTokens,
      generationTime: generationTime(usage?.duration, usage?.timeToFirstToken),
    );
  }

  /// The time spent writing the reply: the whole request less reading the
  /// prompt, which ends with the first token.
  static Duration? generationTime(Duration? total, Duration? firstToken) {
    if (total == null) return null;
    if (firstToken == null || firstToken >= total) return total;
    return total - firstToken;
  }

  @override
  Future<void> unload() async {
    final engine = _engine;
    _engine = null;
    await engine?.dispose();
  }
}
