import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../summarization_provider.dart';
import 'catalog/model_catalog.dart';
import 'device_conditions.dart';
import 'on_device_model_host.dart';
import 'on_device_support.dart';
import 'token_budget.dart';

class OnDeviceProvider implements SummarizationProvider {
  final String? modelPath;
  final String? fingerprint;
  final int maxTokens;
  final int maxContentChars;
  final OnDeviceModelHost _host;
  final bool _supported;
  final DeviceConditionsReader _conditions;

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

  @override
  String get id {
    final path = modelPath;
    if (path == null || path.isEmpty) return 'device:none';
    final stamp = fingerprint;
    return 'device:${p.basename(path)}${stamp == null ? '' : '@$stamp'}';
  }

  @override
  String get displayName => modelFileName(p.basename(modelPath ?? ''));

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
  }) async {
    final reply = await _host.generate(
      modelPath: await _modelFile(),
      system: system,
      user: user,
      maxTokens: tokenBudget(maxTokens, await _conditions.read()),
      temperature: temperature,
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
      system: SummarizationPrompt.system,
      user: SummarizationPrompt.user(
        query: query,
        content: content,
        maxContentChars: maxContentChars,
      ),
      maxTokens: maxTokens,
      temperature: 0.2,
    );
    if (summary.isEmpty) {
      throw SummarizationException(L10n.current.onDeviceEmptySummary);
    }
    return summary;
  }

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
}
