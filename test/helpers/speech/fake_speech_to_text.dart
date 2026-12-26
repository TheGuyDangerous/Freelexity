import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class FakeSpeechToText extends Fake implements stt.SpeechToText {
  bool initializeResult = true;
  bool permission = true;
  bool listening = false;
  int stopCalls = 0;
  int cancelCalls = 0;

  stt.SpeechErrorListener? errorCallback;
  stt.SpeechStatusListener? statusCallback;
  stt.SpeechResultListener? resultListener;
  stt.SpeechSoundLevelChange? levelListener;
  stt.SpeechListenOptions? usedOptions;
  String? finalAfterStop;
  String? broken;
  List<String> languages = ['en-US'];
  final List<String?> listenedIn = [];

  Duration? get usedPauseFor => usedOptions?.pauseFor;
  Duration? get usedListenFor => usedOptions?.listenFor;

  @override
  Future<List<stt.LocaleName>> locales() async => [
    for (final id in languages) stt.LocaleName(id, id),
  ];

  @override
  Future<bool> initialize({
    stt.SpeechErrorListener? onError,
    stt.SpeechStatusListener? onStatus,
    Object? debugLogging = false,
    Duration finalTimeout = stt.SpeechToText.defaultFinalTimeout,
    List<stt.SpeechConfigOption>? options,
  }) async {
    errorCallback = onError;
    statusCallback = onStatus;
    return initializeResult;
  }

  @override
  Future<bool> get hasPermission async => permission;

  @override
  bool get isListening => listening;

  @override
  Future<void> listen({
    stt.SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    stt.SpeechSoundLevelChange? onSoundLevelChange,
    Object? cancelOnError = false,
    Object? partialResults = true,
    Object? onDevice = false,
    stt.ListenMode listenMode = stt.ListenMode.confirmation,
    Object? sampleRate = 0,
    stt.SpeechListenOptions? listenOptions,
  }) async {
    final locale = listenOptions?.localeId;
    listenedIn.add(locale);
    if (locale != null && locale == broken) {
      throw stt.ListenFailedException('no recogniser for $locale');
    }
    resultListener = onResult;
    levelListener = onSoundLevelChange;
    usedOptions = listenOptions;
    listening = true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    listening = false;
    final words = finalAfterStop;
    if (words == null) return;
    unawaited(Future.microtask(() => result(words, isFinal: true)));
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    listening = false;
  }

  void result(String words, {bool isFinal = false}) => resultListener!(
    SpeechRecognitionResult.init([
      SpeechRecognitionWords(words, null, 0.9),
    ], isFinal ? ResultType.finalResult : ResultType.partial),
  );
  void status(String status) => statusCallback!(status);
  void error(String message) =>
      errorCallback!(SpeechRecognitionError(message, true));
}
