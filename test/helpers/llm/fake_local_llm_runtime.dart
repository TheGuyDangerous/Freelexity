import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:freelexity/services/llm/on_device/local_llm_runtime.dart';

class FakeLocalLlmRuntime implements LocalLlmRuntime {
  FakeLocalLlmRuntime({this.reply = 'On-device summary.'});

  String reply;

  int? replyTokens;
  Duration? replyTime;
  Object? loadError;
  Object? generateError;

  Completer<void>? loadGate;
  Completer<void>? generateGate;

  final List<String> events = [];
  String? loadedPath;
  int? lastContextSize;
  String? lastSystem;
  String? lastUser;
  int? lastMaxTokens;
  double? lastTemperature;
  String? lastGrammar;
  bool isCutOff = false;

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
    String? grammar,
    ValueChanged<String>? onText,
  }) async {
    events.add('generate');
    lastSystem = system;
    lastUser = user;
    lastMaxTokens = maxTokens;
    lastTemperature = temperature;
    lastGrammar = grammar;
    if (generateGate != null) await generateGate!.future;
    if (generateError != null) throw generateError!;
    onText?.call(reply);
    return LocalLlmReply(
      reply,
      completionTokens: replyTokens,
      generationTime: replyTime,
      isCutOff: isCutOff,
    );
  }

  @override
  void stop() {
    events.add('stop');
    generateGate?.complete();
  }

  @override
  Future<void> unload() async {
    if (loadedPath != null) events.add('unload $loadedPath');
    loadedPath = null;
  }
}
