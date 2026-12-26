import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../utils/audio_helpers.dart';
import 'speech_output.dart';

class TtsSpeechOutput implements SpeechOutput {
  TtsSpeechOutput({
    FlutterTts? tts,
    this.voiceName,
    this.voiceLocale,
    this.speechRate,
  }) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  final String? voiceName;
  final String? voiceLocale;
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
        debugPrint('Could not use the voice $voice: $e');
      }
    }
    final rate = speechRate;
    if (rate != null) await _tts.setSpeechRate(rate);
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
