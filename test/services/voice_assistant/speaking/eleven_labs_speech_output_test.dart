import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/speaking/audio_clip_player.dart';
import 'package:freelexity/services/voice_assistant/speaking/eleven_labs_speech_output.dart';
import 'package:http/http.dart' as http;

import '../../../helpers/speech/eleven_labs_api_setup.dart';

class _FakePlayer implements AudioClipPlayer {
  final List<Uint8List> played = [];
  int stops = 0;

  @override
  Future<void> play(Uint8List bytes) async => played.add(bytes);

  @override
  Future<void> stop() async => stops++;
}

void main() {
  setUp(requests.clear);

  test('plays what ElevenLabs read', () async {
    final player = _FakePlayer();
    final output = ElevenLabsSpeechOutput(
      api: api((_) async => http.Response.bytes(mp3, 200)),
      voiceId: 'voice-1',
      player: player,
    );

    await output.speak('Hello.');

    expect(player.played.single, mp3);
  });

  test('plays nothing when stopped while ElevenLabs reads', () async {
    final reply = Completer<http.Response>();
    final player = _FakePlayer();
    final output = ElevenLabsSpeechOutput(
      api: api((_) => reply.future),
      voiceId: 'voice-1',
      player: player,
    );

    final speaking = output.speak('A long answer.');
    await pumpEventQueue();
    await output.stop();
    reply.complete(http.Response.bytes(mp3, 200));
    await speaking;

    expect(player.played, isEmpty);
    expect(player.stops, 1);
  });

  test('says nothing for blank text', () async {
    final output = ElevenLabsSpeechOutput(
      api: api((_) async => fail('nothing to read')),
      voiceId: 'v',
      player: _FakePlayer(),
    );

    await output.speak('  ');
    expect(requests, isEmpty);
  });
}
