import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../utils/audio_helpers.dart';
import 'speech_output.dart';

/// [SpeechOutput] backed by the system text-to-speech engine (`flutter_tts`),
/// with the same voice settings the thread screen uses, in the app's
/// language, unless the assistant page in Settings picked a voice or a
/// speed.
class TtsSpeechOutput implements SpeechOutput {
  TtsSpeechOutput({
    FlutterTts? tts,
    this.voiceName,
    this.voiceLocale,
    this.speechRate,
  }) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;

  /// A system voice to read with, with its [voiceLocale]; null keeps the
  /// default voice of the app's language.
  final String? voiceName;
  final String? voiceLocale;

  /// Null keeps the app's usual speed.
  final double? speechRate;
  bool _configured = false;
  Completer<void>? _speaking;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    await initializeTts(_tts);
    final voice = voiceName;
    final locale = voiceLocale;
    if (voice != null && locale != null) {
      try {
        await _tts.setVoice({'name': voice, 'locale': locale});
      } catch (e) {
        // An uninstalled voice: keep the default one.
        debugPrint('Could not use the voice $voice: $e');
      }
    }
    final rate = speechRate;
    if (rate != null) await _tts.setSpeechRate(rate);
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
