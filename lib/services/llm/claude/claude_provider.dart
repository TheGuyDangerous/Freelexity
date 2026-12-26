import 'package:flutter/foundation.dart';

import '../../../l10n/l10n.dart';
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
    ValueChanged<String>? onText,
  }) async {
    final reply = await _api.ask(
      model: model,
      system: SummarizationPrompt.system,
      content: SummarizationPrompt.user(query: query, content: content),
      onText: onText,
    );
    if (reply.model.isNotEmpty) _writer = reply.model;
    if (!reply.wasCutOff) return reply.text;
    return '${reply.text}\n\n${L10n.current.claudeCutOff}';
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
