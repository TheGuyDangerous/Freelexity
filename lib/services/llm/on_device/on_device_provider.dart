import 'dart:io';

import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'device_conditions.dart';
import 'on_device_model_host.dart';
import 'on_device_support.dart';

/// Summarizes with a GGUF model running on the phone: no network and no
/// API key needed.
class OnDeviceProvider implements SummarizationProvider {
  OnDeviceProvider({
    required this.modelPath,
    this.fingerprint,
    OnDeviceModelHost? host,
    this.maxTokens = 512,
    this.maxContentChars = 4000,
    bool? supported,
    DeviceConditionsReader? conditions,
  }) : _host = host ?? OnDeviceModelHost.instance,
       _supported = supported ?? onDeviceInferenceSupported(),
       _conditions = conditions ?? DeviceConditionsReader();

  /// The selected GGUF file, or null when none is selected.
  final String? modelPath;

  /// Tells this copy of the file from another one with the same name, such
  /// as a different GGUF imported under that name (see [fingerprintOf]).
  final String? fingerprint;

  /// Summary length limit. Small models on phone CPUs write a few tokens a
  /// second, so this also caps how long a search waits.
  final int maxTokens;

  /// Page text beyond this is cut so the prompt fits the context window.
  final int maxContentChars;

  final OnDeviceModelHost _host;

  /// False on a CPU the app has no llama.cpp for (32-bit phones).
  final bool _supported;

  /// The phone's temperature and battery.
  final DeviceConditionsReader _conditions;

  /// How many tokens the model may write now: none on a phone that is
  /// already throttling hard for heat, half of [limit] on a warm phone, in
  /// battery saver or on a low battery that is not charging.
  Future<int> _tokenBudget(int limit) async {
    final now = await _conditions.read();
    if (now.tooHot) {
      throw SummarizationException(L10n.current.onDeviceTooHot);
    }
    return now.shouldSave ? limit ~/ 2 : limit;
  }

  @override
  String get id {
    final path = modelPath;
    if (path == null || path.isEmpty) return 'device:none';
    final stamp = fingerprint;
    return 'device:${p.basename(path)}${stamp == null ? '' : '@$stamp'}';
  }

  /// The file's size and modification time: summaries are cached per
  /// provider [id], and the file name alone would serve the summaries of a
  /// replaced model. Hashing a model of several gigabytes for every search
  /// would take too long. Null when the file cannot be read.
  static Future<String?> fingerprintOf(String path) async {
    try {
      final stat = await File(path).stat();
      if (stat.type == FileSystemEntityType.notFound) return null;
      return '${stat.size}-${stat.modified.millisecondsSinceEpoch}';
    } on FileSystemException {
      return null;
    }
  }

  @override
  String get displayName => 'On-device model';

  /// The selected model file, or a [SummarizationException] saying why
  /// there is none.
  Future<String> _modelFile() async {
    if (!_supported) {
      throw SummarizationException(L10n.current.onDeviceUnsupportedCpu);
    }
    final path = modelPath;
    if (path == null || path.isEmpty) {
      throw SummarizationException(L10n.current.onDeviceNoModel);
    }
    if (!await File(path).exists()) {
      throw SummarizationException(
        L10n.current.onDeviceModelMissing(p.basename(path)),
      );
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
      maxTokens: await _tokenBudget(maxTokens),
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
      maxTokens: await _tokenBudget(maxTokens),
    );

    final summary = SummarizationPrompt.cleanReply(reply);
    if (summary.isEmpty) {
      throw SummarizationException(L10n.current.onDeviceEmptySummary);
    }
    return summary;
  }
}
