import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'claude_api.dart';
import 'claude_exception.dart';
import 'claude_key_store.dart';

const String defaultClaudeModel = 'claude-opus-5-5';

class ClaudeModels {
  static const String prefsKey = 'claudeModels';
  static const List<String> builtIn = [
    defaultClaudeModel,
    'claude-sonnet-5-5',
    'claude-haiku-5-5',
    'claude-fable-5-2',
  ];

  const ClaudeModels();

  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final models = prefs.getStringList(prefsKey) ?? const [];
    return models.isEmpty ? builtIn : models;
  }

  Future<void> refresh() async {
    final key = await const ClaudeKeyStore().read();
    if (key.isEmpty) return;
    try {
      await save(await const ClaudeApi().listModels(key));
    } on ClaudeException catch (e) {
      debugPrint('Could not refresh the Claude models: ${e.problem.name}');
    }
  }

  Future<void> save(List<String> models) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(prefsKey, models);
  }
}

String claudeModelLine(String id) => id.split('-').elementAtOrNull(1) ?? id;

String claudeModelName(String id) => id
    .replaceFirst('claude-', '')
    .replaceFirst(RegExp(r'-\d{8}$'), '')
    .replaceFirstMapped(RegExp(r'(\d+)-(\d+)$'), (m) => '${m[1]}.${m[2]}')
    .split('-')
    .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
    .join(' ');

List<String> readClaudeModels(String body) {
  final data = jsonDecode(body) as Map<String, dynamic>;
  return (data['data'] as List<dynamic>)
      .cast<Map<String, dynamic>>()
      .where((model) => _supports(model, 'effort'))
      .where((model) => _supports(model, 'image_input'))
      .map((model) => model['id'] as String)
      .toList();
}

bool _supports(Map<String, dynamic> model, String name) {
  final capabilities = model['capabilities'] as Map<String, dynamic>? ?? {};
  final capability = capabilities[name] as Map<String, dynamic>? ?? {};
  return capability['supported'] == true;
}
