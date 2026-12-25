import 'dart:io';

import 'package:path/path.dart' as p;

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

  @override
  Future<String> summarize({
    required String content,
    required String query,
  }) async {
    final path = modelPath;
    if (path == null || path.isEmpty) {
      throw const SummarizationException(
          'No on-device model is selected. Download or import one in Settings > Summarization.');
    }
    if (!await File(path).exists()) {
      throw SummarizationException(
          'The model file ${p.basename(path)} is missing. Download or import it again in Settings > Summarization.');
    }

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
      throw const SummarizationException(
          'The on-device model returned an empty summary.');
    }
    return summary;
  }
}
