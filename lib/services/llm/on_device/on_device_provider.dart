import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../../../l10n/l10n.dart';
import '../prompt/checked_answer.dart';
import '../prompt/clean_reply.dart';
import '../prompt/small_model_prompt.dart';
import '../summarization_provider.dart';
import 'catalog/model_catalog.dart';
import 'device_conditions.dart';
import 'on_device_model_host.dart';
import 'on_device_support.dart';
import 'storage/model_fingerprint.dart';
import 'usable_model_file.dart';

class OnDeviceProvider implements SummarizationProvider {
  final String? modelPath;
  final String? fingerprint;
  final OnDeviceModelHost _host;
  final bool _supported;
  final DeviceConditionsReader _conditions;

  OnDeviceProvider({
    required this.modelPath,
    this.fingerprint,
    OnDeviceModelHost? host,
    bool? supported,
    DeviceConditionsReader? conditions,
  }) : _host = host ?? OnDeviceModelHost.instance,
       _supported = supported ?? onDeviceInferenceSupported(),
       _conditions = conditions ?? DeviceConditionsReader();

  @override
  String get id => onDeviceModelId(modelPath, fingerprint);

  @override
  String get displayName => modelFileName(p.basename(modelPath ?? ''));

  Future<void> warmUp() async =>
      _host.warmUp(await _modelFile(), system: smallModelInstructions);

  Future<String> _modelFile() =>
      usableModelFile(modelPath, _conditions, isSupported: _supported);

  @override
  Future<String> complete({
    required String system,
    required String user,
    int maxTokens = 350,
    double temperature = 0.7,
    String? grammar,
    ValueChanged<String>? onText,
  }) async {
    final reply = await _host.generate(
      modelPath: await _modelFile(),
      system: system,
      user: user,
      maxTokens: maxTokens,
      temperature: temperature,
      grammar: grammar,
      onText: onText,
    );
    final text = cleanReply(reply);
    if (text.isEmpty) {
      throw SummarizationException(L10n.current.onDeviceEmptySummary);
    }
    return text;
  }

  @override
  Future<String> summarize({
    required String content,
    required String query,
    String written = '',
    bool isShort = false,
    ValueChanged<String>? onText,
  }) async {
    final prompt = smallModelPrompt(
      question: query,
      content: content,
      written: written,
      isShort: isShort || (await _conditions.read()).shouldSave,
    );
    final summary = await complete(
      system: prompt.system,
      user: prompt.user,
      grammar: prompt.grammar,
      maxTokens: 1100,
      temperature: 0.2,
      onText: onText == null
          ? null
          : (text) =>
                onText(checkedDraft(text, question: query, content: content)),
    );
    final answer = checkedAnswer(summary, question: query, content: content);
    final isNothing = answer.isEmpty && written.isEmpty;
    return isNothing ? L10n.current.answerNotFound : answer;
  }
}
