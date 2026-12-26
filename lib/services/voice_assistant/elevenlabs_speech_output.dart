import 'audio_clip_player.dart';
import 'elevenlabs_api.dart';
import 'speech_output.dart';

export 'elevenlabs_api.dart';
export 'elevenlabs_exception.dart';
export 'elevenlabs_voice.dart';

class ElevenLabsSpeechOutput implements SpeechOutput {
  final ElevenLabsApi _api;
  final String voiceId;
  final AudioClipPlayer _player;
  int _speech = 0;

  ElevenLabsSpeechOutput({
    required this._api,
    required this.voiceId,
    AudioClipPlayer? player,
  }) : _player = player ?? AudioplayersClipPlayer();

  @override
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    final speech = ++_speech;
    final audio = await _api.speech(text, voiceId: voiceId);
    if (speech != _speech) return;
    await _player.play(audio);
  }

  @override
  Future<void> stop() async {
    _speech++;
    await _player.stop();
  }
}
