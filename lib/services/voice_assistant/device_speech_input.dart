import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'device_speech_events.dart';
import 'recognizer_language.dart';
import 'speech_input.dart';

class DeviceSpeechInput implements SpeechInput {
  static const Duration _listenFor = Duration(seconds: 30);
  static const Duration _pauseFor = Duration(seconds: 3);

  final SpeechToText _speech;
  final RecognizerLanguage _language;
  final Duration finalResultTimeout;
  final _events = DeviceSpeechEvents();

  DeviceSpeechInput({
    SpeechToText? speech,
    this.finalResultTimeout = const Duration(seconds: 2),
    String? Function()? appLanguage,
    List<Locale> Function()? phoneLocales,
  }) : _speech = speech ?? SpeechToText(),
       _language = RecognizerLanguage(
         speech ?? SpeechToText(),
         appLanguage,
         phoneLocales,
       );

  @override
  Future<SpeechReadiness> prepare() async {
    final ready = await _speech.initialize(
      onError: _events.onError,
      onStatus: _events.onStatus,
    );
    if (ready) {
      await _language.find();
      return SpeechReadiness.ready;
    }
    return await _speech.hasPermission
        ? SpeechReadiness.unavailable
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(SpeechInputCallbacks callbacks) async {
    _events.open(callbacks);
    try {
      await _listenInAppLanguage();
    } catch (e) {
      _events.close();
      rethrow;
    }
  }

  Future<void> _listenInAppLanguage() async {
    final localeId = _language.localeId;
    if (localeId == null) return _listen();
    try {
      await _listen(localeId);
    } on ListenFailedException catch (error) {
      debugPrint('Cannot listen in $localeId: $error');
      _language.giveUp();
      await _listen();
    }
  }

  Future<void> _listen([String? localeId]) => _speech.listen(
    onResult: _events.onResult,
    onSoundLevelChange: _events.onLevel,
    listenOptions: SpeechListenOptions(
      listenFor: _listenFor,
      pauseFor: _pauseFor,
      localeId: localeId,
      partialResults: true,
      cancelOnError: true,
      listenMode: ListenMode.search,
    ),
  );

  @override
  Future<String> stop() async {
    if (!_events.isActive) return _events.words;
    final finalWords = _events.finalWords;
    if (_speech.isListening) await _speech.stop();
    final words = await finalWords.timeout(
      finalResultTimeout,
      onTimeout: () => _events.words,
    );
    _events.close();
    return words.trim().isEmpty ? _events.words : words;
  }

  @override
  Future<void> cancel() async {
    _events.drop();
    await _speech.cancel();
  }
}
