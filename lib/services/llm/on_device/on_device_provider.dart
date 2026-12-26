import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'on_device_model_host.dart';

/// Summarizes with a GGUF model running on the phone: no network and no
/// API key needed.
class OnDeviceProvider implements SummarizationProvider {
  OnDeviceProvider({
    required this.modelPath,
    OnDeviceModelHost? host,
    this.maxTokens = 512,
    this.maxContentChars = 4000,
  }) : _host = host ?? OnDeviceModelHost.instance;

  /// The selected GGUF file, or null when none is selected.
  final String? modelPath;

  /// Summary length limit. Small models on phone CPUs write a few tokens a
  /// second, so this also caps how long a search waits.
  final int maxTokens;

  /// Page text beyond this is cut so the prompt fits the context window.
  final int maxContentChars;

  final OnDeviceModelHost _host;

  @override
  String get id {
    final path = modelPath;
    return 'device:${path == null || path.isEmpty ? 'none' : p.basename(path)}';
  }

  @override
  String get displayName => 'On-device model';

  /// The selected model file, or a [SummarizationException] saying why
  /// there is none.
  Future<String> _modelFile() async {
    final path = modelPath;
    if (path == null || path.isEmpty) {
      throw SummarizationException(L10n.current.onDeviceNoModel);
    }
    if (!await File(path).exists()) {
      throw SummarizationException(
          L10n.current.onDeviceModelMissing(p.basename(path)));
    }
    return path;
  }

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) async {
    final path = await _modelFile();
    final reply = await _host.generate(
      modelPath: path,
      system: system,
      user: user,
      maxTokens: maxTokens,
      temperature: temperature,
    );
    return SummarizationPrompt.cleanReply(reply);
  }

  @override
  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    final path = await _modelFile();

    final reply = await _host.generate(
      modelPath: path,
      system: SummarizationPrompt.system,
      user: SummarizationPrompt.user(
        query: query,
        content: content,
        maxContentChars: maxContentChars,
      ),
      maxTokens: maxTokens,
    );

    final summary = SummarizationPrompt.cleanReply(reply);
    if (summary.isEmpty) {
      throw SummarizationException(L10n.current.onDeviceEmptySummary);
    }
    return summary;
  }
}
