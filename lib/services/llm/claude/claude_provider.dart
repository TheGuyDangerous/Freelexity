import 'package:flutter/foundation.dart';

import '../prompt/cut_off_answer.dart';
import '../prompt/large_model_prompt.dart';
import '../summarization_provider.dart';
import 'claude_api.dart';
import 'claude_models.dart';

class ClaudeProvider implements SummarizationProvider {
  final String model;
  final ClaudeApi _api;
  late String _writer = model;

  ClaudeProvider({required this.model, this._api = const ClaudeApi()});

  @override
  String get id => 'claude:$model';

  @override
  String get displayName => claudeModelName(_writer);

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  }) async {
    final prompt = largeModelPrompt(
      question: query,
      content: content,
      written: written,
      isShort: isShort,
    );
    final reply = await _api.ask(
      model: model,
      system: prompt.system,
      content: prompt.user,
      onText: onText,
    );
    if (reply.model.isNotEmpty) _writer = reply.model;
    return reply.wasCutOff ? endAtLastSentence(reply.text) : reply.text;
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  }) async {
    final reply = await _api.ask(
      model: model,
      system: system,
      content: user,
      onText: onText,
    );
    return reply.text;
  }
}
