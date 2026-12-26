import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import 'speech_input.dart';

/// [SpeechInput] backed by the phone's own recogniser (`speech_to_text`).
///
/// When a language is picked in the app's settings it listens in that
/// language, not in the recogniser's default (the phone's language), so a
/// question asked in Spanish to an app set to Spanish is understood. When
/// the app follows the phone, so does the recogniser, also for a phone
/// language the app is not translated to.
class DeviceSpeechInput implements SpeechInput {
  DeviceSpeechInput({
    stt.SpeechToText? speech,
    this.listenFor = const Duration(seconds: 30),
    this.pauseFor = const Duration(seconds: 3),
    this.finalResultTimeout = const Duration(seconds: 2),
    String? Function()? appLanguage,
    List<Locale> Function()? phoneLocales,
  })  : _speech = speech ?? stt.SpeechToText(),
        _appLanguage = appLanguage ?? (() => null),
        _phoneLocales =
            phoneLocales ?? (() => PlatformDispatcher.instance.locales);

  final stt.SpeechToText _speech;

  /// The language code picked in the app's settings, such as `es`, or null
  /// when the app follows the phone.
  final String? Function() _appLanguage;

  /// The phone's languages, to pick the region (es-MX rather than es-ES).
  final List<Locale> Function() _phoneLocales;

  /// The recogniser language to listen in, or null for its default.
  String? _localeId;

  /// Languages the recogniser listed but could not listen in.
  final Set<String> _unusable = {};

  /// Longest single question.
  final Duration listenFor;

  /// How long a pause ends the question.
  final Duration pauseFor;

  /// How long [stop] waits for the recogniser's final result before it
  /// settles for the last partial words.
  final Duration finalResultTimeout;

  SpeechInputCallbacks? _callbacks;
  Completer<String>? _final;
  String _words = '';
  bool _active = false;

  /// Errors the Android recogniser reports when it heard nothing usable.
  static const _noSpeechErrors = {'error_no_match', 'error_speech_timeout'};

  @override
  Future<SpeechReadiness> prepare() async {
    final ready = await _speech.initialize(
      onError: _handleError,
      onStatus: _handleStatus,
    );
    if (ready) {
      _localeId = await _recognizerLanguage();
      return SpeechReadiness.ready;
    }
    // initialize() asks for the mic permission itself; it also fails when the
    // device has no recogniser, which is a different message for the user.
    return await _speech.hasPermission
        ? SpeechReadiness.unavailable
        : SpeechReadiness.permissionDenied;
  }

  @override
  Future<void> start(SpeechInputCallbacks callbacks) async {
    _callbacks = callbacks;
    _words = '';
    _final = Completer<String>();
    _active = true;
    try {
      final localeId = _localeId;
      if (localeId != null) {
        try {
          await _listen(localeId);
          return;
        } on stt.ListenFailedException catch (error) {
          // The recogniser listed a language it then cannot listen in.
          debugPrint('Cannot listen in $localeId: $error');
          _unusable.add(localeId);
          _localeId = null;
        }
      }
      await _listen(null);
    } catch (e) {
      _active = false;
      rethrow;
    }
  }

  Future<void> _listen(String? localeId) => _speech.listen(
        onResult: _handleResult,
        onSoundLevelChange: _handleLevel,
        listenOptions: stt.SpeechListenOptions(
          listenFor: listenFor,
          pauseFor: pauseFor,
          localeId: localeId,
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.search,
        ),
      );

  /// The recogniser's id for the language picked in the app, in the phone's
  /// region for it when the recogniser has that, or null to listen in the
  /// recogniser's default language.
  Future<String?> _recognizerLanguage() async {
    final picked = _appLanguage();
    if (picked == null) return null;
    try {
      final language = _languageOf(picked);
      final available = [
        for (final locale in await _speech.locales())
          if (_languageOf(locale.localeId) == language &&
              !_unusable.contains(locale.localeId))
            locale.localeId,
      ];
      if (available.isEmpty) return null;
      for (final phone in _phoneLocales()) {
        if (phone.languageCode != language) continue;
        for (final id in available) {
          if (id.split(_separator).last.toUpperCase() == phone.countryCode) {
            return id;
          }
        }
      }
      return available.first;
    } catch (error) {
      debugPrint('Could not look up the speech languages: $error');
      return null;
    }
  }

  /// Android writes "es-ES" or "es_ES".
  static final _separator = RegExp('[-_]');

  static String _languageOf(String id) =>
      id.split(_separator).first.toLowerCase();

  @override
  Future<String> stop() async {
    final pending = _final;
    if (!_active || pending == null) return _words;
    if (_speech.isListening) await _speech.stop();
    final words = await pending.future
        .timeout(finalResultTimeout, onTimeout: () => _words);
    _active = false;
    return words.trim().isEmpty ? _words : words;
  }

  @override
  Future<void> cancel() async {
    _active = false;
    _completeFinal('');
    await _speech.cancel();
  }

  void _handleResult(SpeechRecognitionResult result) {
    if (!_active) return;
    _words = result.recognizedWords;
    _callbacks?.onWords(_words);
    if (result.finalResult) {
      _completeFinal(_words);
      _callbacks?.onEnd();
    }
  }

  void _handleStatus(String status) {
    if (!_active) return;
    if (status == stt.SpeechToText.doneStatus ||
        status == stt.SpeechToText.notListeningStatus) {
      _callbacks?.onEnd();
    }
    if (status == stt.SpeechToText.doneStatus) _completeFinal(_words);
  }

  void _handleError(SpeechRecognitionError error) {
    if (!_active) return;
    _completeFinal(_words);
    final kind = _noSpeechErrors.contains(error.errorMsg)
        ? SpeechInputErrorKind.noSpeech
        : SpeechInputErrorKind.failed;
    _callbacks?.onError(SpeechInputException(kind, error.errorMsg));
  }

  void _handleLevel(double level) {
    if (!_active) return;
    _callbacks?.onLevel(normalizeRmsDb(level));
  }

  void _completeFinal(String words) {
    final pending = _final;
    if (pending != null && !pending.isCompleted) pending.complete(words);
  }

  /// Android reports the input level as RMS dB, roughly -2 (quiet) to 10
  /// (loud). Maps that to 0..1.
  static double normalizeRmsDb(double rmsDb) =>
      ((rmsDb + 2) / 12).clamp(0.0, 1.0);
}
