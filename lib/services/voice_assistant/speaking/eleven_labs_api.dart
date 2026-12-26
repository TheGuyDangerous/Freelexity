import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../../l10n/l10n.dart';
import 'eleven_labs_exception.dart';
import 'eleven_labs_voice.dart';

class ElevenLabsApi {
  static const String _host = 'api.elevenlabs.io';
  static const String model = 'eleven_multilingual_v2';

  final String apiKey;
  final http.Client? _client;

  ElevenLabsApi({required this.apiKey, this._client});

  Map<String, String> get _headers => {
    'xi-api-key': apiKey.trim(),
    'Content-Type': 'application/json',
  };

  Future<List<ElevenLabsVoice>> voices() async {
    final response = await _send(
      (client) => client.get(Uri.https(_host, '/v1/voices'), headers: _headers),
      const Duration(seconds: 15),
    );
    final Object? data;
    try {
      data = jsonDecode(response.body);
    } on FormatException {
      throw ElevenLabsException(L10n.current.elevenLabsFailed('200'));
    }
    final list = data is Map ? data['voices'] : null;
    return [
      if (list is List)
        for (final voice in list)
          if (voice case {
            'voice_id': final String id,
            'name': final String name,
          })
            ElevenLabsVoice(id: id, name: name),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Future<Uint8List> speech(String text, {required String voiceId}) async {
    final response = await _send(
      (client) => client.post(
        Uri.https(_host, '/v1/text-to-speech/$voiceId', {
          'output_format': 'mp3_44100_128',
        }),
        headers: {..._headers, 'Accept': 'audio/mpeg'},
        body: jsonEncode({'text': text, 'model_id': model}),
      ),
      const Duration(seconds: 30),
    );
    if (response.bodyBytes.isEmpty) {
      throw ElevenLabsException(L10n.current.elevenLabsFailed('200'));
    }
    return response.bodyBytes;
  }

  Future<http.Response> _send(
    Future<http.Response> Function(http.Client client) send,
    Duration timeout,
  ) async {
    final client = _client ?? http.Client();
    final http.Response response;
    try {
      response = await send(client).timeout(timeout);
    } on Exception {
      throw ElevenLabsException(L10n.current.elevenLabsUnreachable);
    } finally {
      if (_client == null) client.close();
    }
    switch (response.statusCode) {
      case 200:
        return response;
      case 401 || 403:
        throw ElevenLabsException(L10n.current.elevenLabsKeyRejected);
      case 429:
        throw ElevenLabsException(L10n.current.elevenLabsRateLimited);
      default:
        throw ElevenLabsException(
          L10n.current.elevenLabsFailed('${response.statusCode}'),
        );
    }
  }
}
