import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'voice_engine.dart';

class DeviceVoiceEngine implements VoiceEngine {
  DeviceVoiceEngine({
    SpeechToText? speech,
    Future<bool> Function()? askForMicrophone,
    List<Locale> Function()? languages,
  }) : _speech = speech ?? SpeechToText(),
       _askForMicrophone = askForMicrophone ?? _askWithRecorder,
       _languages = languages ?? (() => PlatformDispatcher.instance.locales);

  final SpeechToText _speech;

  final Future<bool> Function() _askForMicrophone;

  final List<Locale> Function() _languages;

  String? _localeId;

  static const Duration _openTimeout = Duration(seconds: 1);

  static const Duration _resultTimeout = Duration(milliseconds: 1500);

  static const Duration _errorDelay = Duration(milliseconds: 100);

  static const _nothingHeard = {'error_no_match', 'error_speech_timeout'};

  VoiceEngineEvents? _events;
  String _words = '';

  bool _open = false;
  bool _final = false;

  _Wait? _opening;
  _Wait? _finishing;

  Timer? _ending;

  @override
  Future<SpeechReadiness> prepare() async {
    final ready = await _speech.initialize(
      onError: _onError,
      onStatus: _onStatus,
    );
    _speech
      ..errorListener = _onError
      ..statusListener = _onStatus;
    if (ready) {
      if (defaultTargetPlatform != TargetPlatform.iOS) {
        return SpeechReadiness.ready;
      }
      if (!await _speech.hasPermission && !await _askForMicrophone()) {
        return SpeechReadiness.permissionDenied;
      }
      _localeId = await _phoneLanguage();
      return SpeechReadiness.ready;
    }
    return await _speech.hasPermission
        ? SpeechReadiness.unavailable
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(VoiceEngineEvents events) async {
    _events = events;
    _words = '';
    _open = false;
    _final = false;
    _ending = null;
    final opening = _opening = _Wait(_openTimeout);
    try {
      await _listen();
      await opening.done;
      if (!_open) throw StateError('The recogniser did not start listening');
    } finally {
      opening.end();
    }
  }

  Future<void> _listen() async {
    final localeId = _localeId;
    if (localeId != null) {
      try {
        await _speech.listen(
          onResult: _onResult,
          listenOptions: SpeechListenOptions(localeId: localeId),
        );
        return;
      } on ListenFailedException catch (error) {
        debugPrint('Cannot listen in $localeId: $error');
        _localeId = null;
      }
    }
    await _speech.listen(onResult: _onResult);
  }

  Future<String?> _phoneLanguage() async {
    try {
      final available = [
        for (final locale in await _speech.locales()) locale.localeId,
      ];
      for (final wanted in _languages()) {
        final sameLanguage = available.where(
          (id) => id.split(_separator).first == wanted.languageCode,
        );
        if (sameLanguage.isEmpty) continue;
        return sameLanguage.firstWhere(
          (id) => id.split(_separator).last == wanted.countryCode,
          orElse: () => sameLanguage.first,
        );
      }
    } catch (error) {
      debugPrint('Could not look up the speech languages: $error');
    }
    return null;
  }

  static final _separator = RegExp('[-_]');

  static Future<bool> _askWithRecorder() async {
    final recorder = AudioRecorder();
    try {
      return await recorder.hasPermission();
    } finally {
      await recorder.dispose();
    }
  }

  @override
  Future<void> stop() {
    _open = false;
    _ending?.cancel();
    return _speech.stop();
  }

  @override
  Future<String> result({bool silent = false}) async {
    if (!_final) await (_finishing = _Wait(_resultTimeout)).done;
    _events = null;
    return _words;
  }

  @override
  Future<void> cancel() async {
    _events = null;
    _open = false;
    _ending?.cancel();
    _opening?.end();
    _finishing?.end();
    await _speech.cancel();
  }

  @override
  Future<void> dispose() async {}

  void _onResult(SpeechRecognitionResult result) {
    final events = _events;
    if (events == null) return;
    if (result.recognizedWords.isNotEmpty) _words = result.recognizedWords;
    events.onWords(_words);
    if (result.finalResult) {
      _final = true;
      _finishing?.end();
    }
  }

  void _onStatus(String status) {
    if (_events == null) return;
    if (status == SpeechToText.listeningStatus) {
      _open = true;
      _opening?.end();
    } else if (_open &&
        (status == SpeechToText.notListeningStatus ||
            status == SpeechToText.doneStatus)) {
      _ending ??= Timer(_errorDelay, () => _events?.onStopped());
    }
  }

  void _onError(SpeechRecognitionError error) {
    if (_events == null) return;
    _ending?.cancel();
    if (!_open) {
      _opening?.end();
    } else if (_nothingHeard.contains(error.errorMsg)) {
      _events?.onStopped();
    } else {
      _events?.onError(error.errorMsg);
    }
  }
}

class _Wait {
  _Wait(Duration timeout) {
    _timer = Timer(timeout, end);
  }

  late final Timer _timer;
  final _completer = Completer<void>();

  Future<void> get done => _completer.future;

  void end() {
    _timer.cancel();
    if (!_completer.isCompleted) _completer.complete();
  }
}
