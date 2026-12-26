import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'catalog/model_catalog.dart';
import 'device_conditions.dart';
import 'on_device_model_host.dart';
import 'on_device_prompt.dart';
import 'on_device_support.dart';
import 'source_numbers.dart';
import 'token_budget.dart';
import 'usable_model_file.dart';

class OnDeviceProvider implements SummarizationProvider {
  final String? modelPath;
  final String? fingerprint;
  final int maxTokens;
  final OnDeviceModelHost _host;
  final bool _supported;
  final DeviceConditionsReader _conditions;

  OnDeviceProvider({
    required this.modelPath,
    this.fingerprint,
    OnDeviceModelHost? host,
    this.maxTokens = 300,
    bool? supported,
    DeviceConditionsReader? conditions,
  }) : _host = host ?? OnDeviceModelHost.instance,
       _supported = supported ?? onDeviceInferenceSupported(),
       _conditions = conditions ?? DeviceConditionsReader();

  @override
  String get id {
    final path = modelPath;
    if (path == null || path.isEmpty) return 'device:none';
    final stamp = fingerprint;
    return 'device:${p.basename(path)}${stamp == null ? '' : '@$stamp'}';
  }

  @override
  String get displayName => modelFileName(p.basename(modelPath ?? ''));

  void stopWriting() => _host.stopWriting();

  Future<void> warmUp() async => _host.warmUp(
    await usableModelFile(modelPath, isSupported: _supported),
    system: onDeviceSystemPrompt(),
  );

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    ValueChanged<String>? onText,
  }) async {
    final reply = await _host.generate(
      modelPath: await usableModelFile(modelPath, isSupported: _supported),
      system: system,
      user: user,
      maxTokens: tokenBudget(maxTokens, await _conditions.read()),
      temperature: temperature,
      onText: onText,
    );
    return SummarizationPrompt.cleanReply(reply);
  }

  @override
  Future<String> summarize({
    required String content,
    required String query,
    ValueChanged<String>? onText,
  }) async {
    final summary = await complete(
      system: onDeviceSystemPrompt(),
      user: onDevicePrompt(query: query, content: content),
      maxTokens: maxTokens,
      temperature: 0.2,
      onText: onText,
    );
    if (summary.isEmpty) {
      throw SummarizationException(L10n.current.onDeviceEmptySummary);
    }
    return withSourceNumbers(summary, content);
  }
}
