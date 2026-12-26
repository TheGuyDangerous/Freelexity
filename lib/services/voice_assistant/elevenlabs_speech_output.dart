import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../l10n/l10n.dart';
import 'speech_output.dart';

/// Plays one recorded answer. The app uses [AudioplayersClipPlayer]; tests
/// hand in a fake.
abstract interface class AudioClipPlayer {
  /// Plays the MP3 in [bytes] and completes when it has been played or
  /// [stop] was called.
  Future<void> play(Uint8List bytes);

  Future<void> stop();
}

/// An [AudioClipPlayer] on `audioplayers`, through a temporary file, which
/// every platform plays.
class AudioplayersClipPlayer implements AudioClipPlayer {
  AudioplayersClipPlayer({AudioPlayer? player}) : _player = player;

  AudioPlayer? _player;
  Completer<void>? _playing;
  StreamSubscription<void>? _completion;

  @override
  Future<void> play(Uint8List bytes) async {
    await stop();
    final player = _player ??= AudioPlayer();
    final file = File(p.join((await getTemporaryDirectory()).path,
        'freelexity_answer_${DateTime.now().microsecondsSinceEpoch}.mp3'));
    await file.writeAsBytes(bytes, flush: true);
    final playing = _playing = Completer<void>();
    await _completion?.cancel();
    _completion = player.onPlayerComplete.listen((_) => _finish());
    try {
      await player.play(DeviceFileSource(file.path, mimeType: 'audio/mpeg'));
      await playing.future;
    } finally {
      await _completion?.cancel();
      _completion = null;
      unawaited(file.delete().then((_) {}, onError: (Object _) {}));
    }
  }

  @override
  Future<void> stop() async {
    await _player?.stop();
    _finish();
  }

  void _finish() {
    final playing = _playing;
    if (playing != null && !playing.isCompleted) playing.complete();
  }
}

/// ElevenLabs could not read the answer. [message] is for the user, in the
/// app's language.
class ElevenLabsException implements Exception {
  const ElevenLabsException(this.message);

  final String message;

  @override
  String toString() => 'ElevenLabsException: $message';
}

/// A voice of the user's ElevenLabs account.
@immutable
class ElevenLabsVoice {
  const ElevenLabsVoice({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is ElevenLabsVoice && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// The ElevenLabs text-to-speech API: the voices of an account and the
/// spoken answer.
class ElevenLabsApi {
  ElevenLabsApi({required this.apiKey, http.Client? client}) : _client = client;

  static const String _host = 'api.elevenlabs.io';

  /// Reads all four of the app's languages.
  static const String model = 'eleven_multilingual_v2';

  final String apiKey;
  final http.Client? _client;

  Map<String, String> get _headers => {
        'xi-api-key': apiKey.trim(),
        'Content-Type': 'application/json',
      };

  Future<http.Response> _send(
    Future<http.Response> Function(http.Client client) send,
    Duration timeout,
  ) async {
    final client = _client ?? http.Client();
    try {
      return await send(client).timeout(timeout);
    } on TimeoutException {
      throw ElevenLabsException(L10n.current.elevenLabsUnreachable);
    } on Exception {
      throw ElevenLabsException(L10n.current.elevenLabsUnreachable);
    } finally {
      if (_client == null) client.close();
    }
  }

  static void _check(http.Response response) {
    switch (response.statusCode) {
      case 200:
        return;
      case 401 || 403:
        throw ElevenLabsException(L10n.current.elevenLabsKeyRejected);
      case 429:
        throw ElevenLabsException(L10n.current.elevenLabsRateLimited);
      default:
        throw ElevenLabsException(
            L10n.current.elevenLabsFailed('${response.statusCode}'));
    }
  }

  /// The voices the account can use, by name.
  Future<List<ElevenLabsVoice>> voices() async {
    final response = await _send(
      (client) => client.get(Uri.https(_host, '/v1/voices'), headers: _headers),
      const Duration(seconds: 15),
    );
    _check(response);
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
          if (voice
              case {'voice_id': final String id, 'name': final String name})
            ElevenLabsVoice(id: id, name: name),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  /// [text] read by [voiceId], as MP3.
  Future<Uint8List> speech(String text, {required String voiceId}) async {
    final response = await _send(
      (client) => client.post(
        Uri.https(_host, '/v1/text-to-speech/$voiceId',
            {'output_format': 'mp3_44100_128'}),
        headers: {..._headers, 'Accept': 'audio/mpeg'},
        body: jsonEncode({'text': text, 'model_id': model}),
      ),
      const Duration(seconds: 30),
    );
    _check(response);
    if (response.bodyBytes.isEmpty) {
      throw ElevenLabsException(L10n.current.elevenLabsFailed('200'));
    }
    return response.bodyBytes;
  }
}

/// [SpeechOutput] that reads answers with an ElevenLabs voice.
class ElevenLabsSpeechOutput implements SpeechOutput {
  ElevenLabsSpeechOutput({
    required ElevenLabsApi api,
    required this.voiceId,
    AudioClipPlayer? player,
  })  : _api = api,
        _player = player ?? AudioplayersClipPlayer();

  final ElevenLabsApi _api;
  final String voiceId;
  final AudioClipPlayer _player;
  int _speech = 0;

  @override
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    final speech = ++_speech;
    final audio = await _api.speech(text, voiceId: voiceId);
    // Stopped while ElevenLabs was still reading.
    if (speech != _speech) return;
    await _player.play(audio);
  }

  @override
  Future<void> stop() async {
    _speech++;
    await _player.stop();
  }
}

/// Speaks with [primary] and, when it fails (no connection, a rejected
/// key), with [fallback], so the answer is always heard.
class FallbackSpeechOutput implements SpeechOutput {
  FallbackSpeechOutput({required this.primary, required this.fallback});

  final SpeechOutput primary;
  final SpeechOutput fallback;
  int _speech = 0;

  @override
  Future<void> speak(String text) async {
    final speech = ++_speech;
    try {
      await primary.speak(text);
    } catch (e) {
      debugPrint('Speaking with the fallback voice: $e');
      if (speech != _speech) return;
      await fallback.speak(text);
    }
  }

  @override
  Future<void> stop() async {
    _speech++;
    await Future.wait([primary.stop(), fallback.stop()]);
  }
}
