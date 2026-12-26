import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class FakeSpeechEngine extends Fake implements SpeechToText {
  bool available = true;
  bool allowed = true;

  bool opens = true;
  bool micOn = false;
  bool initialized = false;
  SpeechResultListener? onResult;

  List<String> languages = [];
  final List<String?> listenedIn = [];

  String? missing;

  @override
  Future<List<LocaleName>> locales() async => [
    for (final id in languages) LocaleName(id, id),
  ];

  @override
  SpeechStatusListener? statusListener;

  @override
  SpeechErrorListener? errorListener;

  @override
  Future<bool> get hasPermission async => allowed;

  @override
  Future<bool> initialize({
    SpeechErrorListener? onError,
    SpeechStatusListener? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async {
    if (initialized) return true;
    errorListener = onError;
    statusListener = onStatus;
    return initialized = available;
  }

  @override
  Future<dynamic> listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    dynamic cancelOnError = false,
    dynamic partialResults = true,
    dynamic onDevice = false,
    ListenMode listenMode = ListenMode.confirmation,
    dynamic sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    final locale = listenOptions?.localeId;
    listenedIn.add(locale);
    if (locale != null && locale == missing) {
      throw ListenFailedException('No recognizer');
    }
    this.onResult = onResult;
    if (!opens) return;
    micOn = true;
    statusListener!('listening');
  }

  @override
  Future<void> stop() async {
    micOn = false;
    statusListener!('notListening');
  }

  @override
  Future<void> cancel() async => micOn = false;

  void words(String words, {bool isFinal = false}) => onResult!(
    SpeechRecognitionResult.init([
      SpeechRecognitionWords(words, null, 1),
    ], isFinal ? ResultType.finalResult : ResultType.partial),
  );

  void error(String message) =>
      errorListener!(SpeechRecognitionError(message, true));
}
