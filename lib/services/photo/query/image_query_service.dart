import 'dart:typed_data';

import 'package:http/http.dart' as http;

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
  final http.Client? _client;
  final Future<LlmSettings> Function() _readLlmSettings;
  final Duration timeout;

  ImageQueryService({
    this._client,
    Future<LlmSettings> Function()? readLlmSettings,
    this.timeout = const Duration(seconds: 90),
  }) : _readLlmSettings = readLlmSettings ?? LlmSettingsStore().load;

  Future<bool> canDescribe() async {
    final settings = await _readLlmSettings();
    if (settings.provider == SummarizationProviderType.claude) {
      return (await const ClaudeKeyStore().read()).isNotEmpty;
    }
    return VisionTarget.localServer(settings) != null;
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
    final settings = await _readLlmSettings();
    if (settings.provider == SummarizationProviderType.claude) {
      final api = ClaudeApi(client: _client);
      return askClaudeAboutPhoto(api, settings.claudeModel, bytes, mimeType);
    }
    final target = VisionTarget.localServer(settings);
    if (target == null) throw const NoPhotoModelException();
    return askVisionServer(
      target,
      bytes,
      mimeType,
      client: _client,
      timeout: timeout,
    );
  }
}
