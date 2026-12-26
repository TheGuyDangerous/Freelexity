import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_assistant/device_speech_input.dart';
import 'package:freelexity/services/voice_assistant/speech_input.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Stands in for the speech_to_text plugin; the test fires its callbacks.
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
  Duration? usedPauseFor;
  Duration? usedListenFor;

  /// Delivered right after stop(), like the recogniser's last result.
  String? finalAfterStop;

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
    resultListener = onResult;
    levelListener = onSoundLevelChange;
    usedOptions = listenOptions;
    usedPauseFor = pauseFor;
    usedListenFor = listenFor;
    listening = true;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    listening = false;
    final words = finalAfterStop;
    if (words != null) {
      unawaited(Future.microtask(() => result(words, isFinal: true)));
    }
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    listening = false;
  }

  void result(String words, {bool isFinal = false}) =>
      resultListener!(SpeechRecognitionResult(
          [SpeechRecognitionWords(words, null, 0.9)], isFinal));
  void status(String status) => statusCallback!(status);
  void error(String message) =>
      errorCallback!(SpeechRecognitionError(message, true));
}

void main() {
  late FakeSpeechToText speech;
  late DeviceSpeechInput input;
  late List<String> words;
  late List<double> levels;
  late List<SpeechInputException> errors;
  late int ends;

  setUp(() {
    speech = FakeSpeechToText();
    input = DeviceSpeechInput(
      speech: speech,
      finalResultTimeout: const Duration(milliseconds: 20),
    );
    words = [];
    levels = [];
    errors = [];
    ends = 0;
  });

  Future<void> start() async {
    expect(await input.prepare(), SpeechReadiness.ready);
    await input.start(SpeechInputCallbacks(
      onWords: words.add,
      onLevel: levels.add,
      onEnd: () => ends++,
      onError: errors.add,
    ));
  }

  group('prepare', () {
    test('is ready when the recogniser initialises', () async {
      expect(await input.prepare(), SpeechReadiness.ready);
    });

    test('reports a denied permission', () async {
      speech
        ..initializeResult = false
        ..permission = false;

      expect(await input.prepare(), SpeechReadiness.permissionDenied);
    });

    test('reports a missing recogniser when permission is fine', () async {
      speech.initializeResult = false;

      expect(await input.prepare(), SpeechReadiness.unavailable);
    });
  });

  test('listens with partial results and a pause timeout', () async {
    await start();

    expect(speech.listening, isTrue);
    expect(speech.usedOptions!.partialResults, isTrue);
    expect(speech.usedOptions!.cancelOnError, isTrue);
    expect(speech.usedPauseFor, const Duration(seconds: 3));
    expect(speech.usedListenFor, const Duration(seconds: 30));
  });

  test('passes partial words on and ends on the final result', () async {
    await start();

    speech.result('what is');
    speech.result('what is a quasar', isFinal: true);

    expect(words, ['what is', 'what is a quasar']);
    expect(ends, 1);
    expect(await input.stop(), 'what is a quasar');
  });

  test('stop waits for the final result that follows it', () async {
    await start();
    speech.result('how far is the');
    speech.finalAfterStop = 'how far is the moon';

    final result = await input.stop();

    expect(speech.stopCalls, 1);
    expect(result, 'how far is the moon');
  });

  test('stop settles for the partial words when no final result comes',
      () async {
    await start();
    speech.result('half a question');

    expect(await input.stop(), 'half a question');
  });

  test('maps the Android RMS level to 0..1', () async {
    await start();

    speech.levelListener!(-2);
    speech.levelListener!(4);
    speech.levelListener!(10);
    speech.levelListener!(25);

    expect(levels, [0.0, 0.5, 1.0, 1.0]);
  });

  test('turns "no match" and timeouts into no-speech errors', () async {
    await start();

    speech.error('error_no_match');
    speech.error('error_speech_timeout');
    speech.error('error_network');

    expect(errors.map((e) => e.kind), [
      SpeechInputErrorKind.noSpeech,
      SpeechInputErrorKind.noSpeech,
      SpeechInputErrorKind.failed,
    ]);
  });

  test('a done status ends the input', () async {
    await start();

    speech.status(stt.SpeechToText.doneStatus);

    expect(ends, 1);
  });

  test('cancel stops the recogniser and ignores what comes after', () async {
    await start();

    await input.cancel();
    speech.result('ignored', isFinal: true);
    speech.levelListener!(8);
    speech.error('error_network');

    expect(speech.cancelCalls, 1);
    expect(words, isEmpty);
    expect(levels, isEmpty);
    expect(errors, isEmpty);
    expect(ends, 0);
  });
}
