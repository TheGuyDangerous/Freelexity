import 'package:shared_preferences/shared_preferences.dart';

import 'speech_input.dart';

/// Uses Whisper when the user turned it on in settings (`useWhisperModel`),
/// otherwise the device recogniser. The choice is made again on every
/// [prepare] so a settings change applies to the next question.
class PreferredSpeechInput implements SpeechInput {
  PreferredSpeechInput({
    required SpeechInput device,
    required SpeechInput whisper,
    Future<bool> Function()? useWhisper,
  })  : _device = device,
        _whisper = whisper,
        _useWhisper = useWhisper ?? _readUseWhisper;

  static const useWhisperKey = 'useWhisperModel';

  final SpeechInput _device;
  final SpeechInput _whisper;
  final Future<bool> Function() _useWhisper;
  SpeechInput? _current;

  /// The input picked by the last [prepare] (the device one before that).
  SpeechInput get current => _current ?? _device;

  static Future<bool> _readUseWhisper() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(useWhisperKey) ?? false;
  }

  @override
  Future<SpeechReadiness> prepare() async {
    _current = await _useWhisper() ? _whisper : _device;
    return _current!.prepare();
  }

  @override
  Future<void> start(SpeechInputCallbacks callbacks) =>
      current.start(callbacks);

  @override
  Future<String> stop() => current.stop();

  @override
  Future<void> cancel() => current.cancel();
}
