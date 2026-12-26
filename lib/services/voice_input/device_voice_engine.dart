import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../voice_assistant/listening/speech_input.dart';
import 'device_voice_events.dart';
import 'phone_speech_language.dart';
import 'voice_engine.dart';

class DeviceVoiceEngine implements VoiceEngine {
  final SpeechToText _speech;
  final Future<bool> Function() _askForMicrophone;
  final List<Locale> Function() _languages;
  final _events = DeviceVoiceEvents();

  String? _localeId;

  DeviceVoiceEngine({
    SpeechToText? speech,
    Future<bool> Function()? askForMicrophone,
    List<Locale> Function()? languages,
  }) : _speech = speech ?? SpeechToText(),
       _askForMicrophone = askForMicrophone ?? _askWithRecorder,
       _languages = languages ?? (() => PlatformDispatcher.instance.locales);

  static Future<bool> _askWithRecorder() async {
    final recorder = AudioRecorder();
    try {
      return await recorder.hasPermission();
    } finally {
      await recorder.dispose();
    }
  }

  @override
  Future<SpeechReadiness> prepare() async {
    final ready = await _speech.initialize(
      onError: _events.onError,
      onStatus: _events.onStatus,
    );
    _speech
      ..errorListener = _events.onError
      ..statusListener = _events.onStatus;
    if (!ready) {
      return await _speech.hasPermission
          ? SpeechReadiness.unavailable
          : SpeechReadiness.permissionDenied;
    }
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return SpeechReadiness.ready;
    }
    if (!await _speech.hasPermission && !await _askForMicrophone()) {
      return SpeechReadiness.permissionDenied;
    }
    _localeId = await findPhoneSpeechLanguage(_speech, _languages());
    return SpeechReadiness.ready;
  }

  @override
  Future<void> start(VoiceEngineEvents events) => _events.open(events, _listen);

  Future<void> _listen() async {
    final localeId = _localeId;
    if (localeId != null) {
      try {
        await _speech.listen(
          onResult: _events.onResult,
          listenOptions: SpeechListenOptions(localeId: localeId),
        );
        return;
      } on ListenFailedException catch (error) {
        debugPrint('Cannot listen in $localeId: $error');
        _localeId = null;
      }
    }
    await _speech.listen(onResult: _events.onResult);
  }

  @override
  Future<void> stop() {
    _events.close();
    return _speech.stop();
  }

  @override
  Future<String> result({bool silent = false}) => _events.finalWords();

  @override
  Future<void> cancel() {
    _events.drop();
    return _speech.cancel();
  }

  @override
  Future<void> dispose() async {}
}
