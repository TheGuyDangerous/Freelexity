import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/timeouts.dart';

class WhisperService {
  static const String _baseUrl =
      'https://api.groq.com/openai/v1/audio/transcriptions';

  WhisperService({this._client});

  final http.Client? _client;

  static bool isChosen(SharedPreferences prefs) =>
      (prefs.getBool('useWhisperModel') ?? false) &&
      (prefs.getString('groqApiKey') ?? '').isNotEmpty;

  Future<String> transcribeAudio(List<int> audioBytes) async {
    final prefs = await SharedPreferences.getInstance();
    final groqApiKey = prefs.getString('groqApiKey') ?? '';

    if (groqApiKey.isEmpty) {
      throw Exception('Groq API key is not set');
    }

    try {
      final request = http.MultipartRequest('POST', Uri.parse(_baseUrl));
      request.headers.addAll({'Authorization': 'Bearer $groqApiKey'});

      request.files.add(
        http.MultipartFile.fromBytes('file', audioBytes, filename: 'audio.m4a'),
      );

      request.fields['model'] = 'whisper-large-v3';
      request.fields['response_format'] = 'json';

      final response = await (_client?.send(request) ?? request.send()).timeout(
        groqTimeout,
      );
      final responseBody = await response.stream.bytesToString().timeout(
        groqTimeout,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(responseBody) as Map<String, dynamic>;
        return data['text'] as String? ?? '';
      } else {
        throw Exception(
          'Failed to transcribe audio: ${response.statusCode} - $responseBody',
        );
      }
    } catch (e) {
      throw Exception('Error transcribing audio: $e');
    }
  }
}
