import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

import '../../utils/audio_helpers.dart';
import 'speech_output.dart';

/// [SpeechOutput] backed by the system text-to-speech engine (`flutter_tts`),
/// with the same voice settings the thread screen uses, in the app's
/// language.
class TtsSpeechOutput implements SpeechOutput {
  TtsSpeechOutput({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;
  Completer<void>? _speaking;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    await initializeTts(_tts);
    // speak() returns as soon as the text is queued; the handlers below say
    // when it has actually been spoken.
    await _tts.awaitSpeakCompletion(false);
    _tts.setCompletionHandler(_finish);
    _tts.setCancelHandler(_finish);
    _tts.setErrorHandler((message) {
      final speaking = _speaking;
      if (speaking != null && !speaking.isCompleted) {
        speaking.completeError(StateError('Text-to-speech failed: $message'));
      }
    });
  }

  @override
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    await _configure();
    _finish();
    final speaking = Completer<void>();
    _speaking = speaking;
    final queued = await _tts.speak(text);
    if (queued != 1 && !speaking.isCompleted) {
      speaking.completeError(StateError('Text-to-speech refused the text'));
    }
    return speaking.future;
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    _finish();
  }

  void _finish() {
    final speaking = _speaking;
    if (speaking != null && !speaking.isCompleted) speaking.complete();
  }
}
