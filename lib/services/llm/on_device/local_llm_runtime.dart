/// The native inference engine, behind a small seam so the rest of the app
/// (and its tests) never touch llama.cpp directly.
abstract interface class LocalLlmRuntime {
  /// Loads the GGUF file at [modelPath], replacing any loaded model.
  Future<void> load(String modelPath, {required int contextSize});

  /// Runs one chat turn on the loaded model and returns the whole reply.
  Future<LocalLlmReply> generate({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
  });

  /// Frees the loaded model and its memory. Safe to call when none is loaded.
  Future<void> unload();
}

/// A reply of the native engine, with how fast it was written when the
/// engine says.
class LocalLlmReply {
  const LocalLlmReply(this.text, {this.completionTokens, this.generationTime});

  final String text;

  /// Tokens the model wrote, or null when the engine does not report them.
  final int? completionTokens;

  /// How long writing them took, without reading the prompt, or null when
  /// the engine does not report it.
  final Duration? generationTime;
}
