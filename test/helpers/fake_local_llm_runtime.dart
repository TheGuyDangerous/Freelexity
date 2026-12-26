import 'dart:async';

import 'package:freelexity/services/llm/on_device/local_llm_runtime.dart';

/// Records what the app asks of the native runtime and answers from a
/// script instead of running llama.cpp.
class FakeLocalLlmRuntime implements LocalLlmRuntime {
  FakeLocalLlmRuntime({this.reply = 'On-device summary.'});

  String reply;

  /// What the engine reports about the reply's speed.
  int? replyTokens;
  Duration? replyTime;
  Object? loadError;
  Object? generateError;

  /// When set, `load` waits for it, so tests can observe the loading state.
  Completer<void>? loadGate;

  final List<String> events = [];
  String? loadedPath;
  int? lastContextSize;
  String? lastSystem;
  String? lastUser;
  int? lastMaxTokens;
  double? lastTemperature;

  @override
  Future<void> load(String modelPath, {required int contextSize}) async {
    events.add('load $modelPath');
    lastContextSize = contextSize;
    if (loadGate != null) await loadGate!.future;
    if (loadError != null) throw loadError!;
    loadedPath = modelPath;
  }

  @override
  Future<LocalLlmReply> generate({
    required String system,
    required String user,
    required int maxTokens,
    required double temperature,
  }) async {
    events.add('generate');
    lastSystem = system;
    lastUser = user;
    lastMaxTokens = maxTokens;
    lastTemperature = temperature;
    if (generateError != null) throw generateError!;
    return LocalLlmReply(
      reply,
      completionTokens: replyTokens,
      generationTime: replyTime,
    );
  }

  @override
  Future<void> unload() async {
    if (loadedPath != null) events.add('unload $loadedPath');
    loadedPath = null;
  }
}
