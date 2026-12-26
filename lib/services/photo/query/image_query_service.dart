import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../l10n/l10n.dart';
import '../../llm/claude/claude_api.dart';
import '../../llm/claude/claude_key_store.dart';
import '../../llm/llm_settings.dart';
import 'claude_photo_reader.dart';
import 'image_query_errors.dart';
import 'image_query_text.dart';
import 'vision_server.dart';
import 'vision_target.dart';

class ImageQueryService {
  static const String defaultModel = 'qwen/qwen3.8-27b';
  static final Uri endpoint = Uri.parse(
    'https://api.groq.com/openai/v1/chat/completions',
  );

  final http.Client? _client;
  final Future<String?> Function() _readApiKey;
  final Future<LlmSettings> Function() _readLlmSettings;
  final String model;
  final Duration timeout;

  ImageQueryService({
    this._client,
    Future<String?> Function()? readApiKey,
    Future<LlmSettings> Function()? readLlmSettings,
    this.model = defaultModel,
    this.timeout = const Duration(seconds: 30),
  }) : _readApiKey = readApiKey ?? _savedApiKey,
       _readLlmSettings = readLlmSettings ?? LlmSettingsStore().load;

  static Future<String?> _savedApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('groqApiKey');
  }

  Future<String> _apiKey() async => (await _readApiKey())?.trim() ?? '';

  Future<bool> canDescribe() async =>
      await _claudeModel() != null || await _target() != null;

  Future<String?> _claudeModel() async {
    if ((await const ClaudeKeyStore().read()).isEmpty) return null;
    final settings = await _readLlmSettings();
    final isChosen = settings.provider == SummarizationProviderType.claude;
    if (isChosen || await _target() == null) return settings.claudeModel;
    return null;
  }

  Future<VisionTarget?> _target() async {
    final apiKey = await _apiKey();
    if (apiKey.isEmpty) {
      return VisionTarget.localServer(await _readLlmSettings());
    }
    return VisionTarget(
      url: endpoint,
      model: model,
      apiKey: apiKey,
      isLocal: false,
    );
  }

  Future<String> describe(
    Uint8List bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    final query = cleanImageQuery(await _ask(bytes, mimeType));
    if (query.isEmpty) {
      throw ImageQueryException(L10n.current.photoSearchNothingFound);
    }
    return query;
  }

  Future<String> _ask(Uint8List bytes, String mimeType) async {
    final claude = await _claudeModel();
    if (claude != null) {
      final api = ClaudeApi(client: _client);
      return askClaudeAboutPhoto(api, claude, bytes, mimeType);
    }
    final target = await _target();
    if (target == null) throw const MissingGroqApiKeyException();
    return askVisionServer(
      target,
      bytes,
      mimeType,
      client: _client,
      timeout: timeout,
    );
  }
}
