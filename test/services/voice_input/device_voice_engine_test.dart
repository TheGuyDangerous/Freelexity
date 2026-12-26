import 'dart:ui';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/services/voice_input/device_voice_engine.dart';
import 'package:freelexity/services/voice_input/voice_engine.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// The plugin, with the microphone and the phone's answers played by the test.
class FakeSpeechToText extends Fake implements SpeechToText {
  bool available = true;
  bool allowed = true;

  /// Whether listen() reports that the microphone is on, as phones do.
  bool opens = true;
  bool micOn = false;
  bool initialized = false;
  SpeechResultListener? onResult;

  /// What locales() lists, and the languages listen() was called with.
  List<String> languages = [];
  final List<String?> listenedIn = [];

  /// A language that is listed but has no recogniser.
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

  /// Like the plugin, keeps the listeners of the first successful call.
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

void main() {
  late FakeSpeechToText speech;
  late DeviceVoiceEngine engine;
  late List<String> events;

  VoiceEngineEvents record([String session = '']) => VoiceEngineEvents(
    onWords: (words) => events.add('${session}words $words'),
    onSpeech: () => events.add('${session}speech'),
    onStopped: () => events.add('${session}stopped'),
    onError: (error) => events.add('${session}error $error'),
  );

  setUp(() {
    speech = FakeSpeechToText();
    engine = DeviceVoiceEngine(speech: speech);
    events = [];
  });

  void listen(FakeAsync time) {
    engine.prepare();
    engine.start(record());
    time.flushMicrotasks();
    expect(speech.micOn, isTrue);
  }

  /// What [DeviceVoiceEngine.result] gives, or null while it still waits.
  String? Function() result() {
    String? words;
    engine.result().then((value) => words = value);
    return () => words;
  }

  test('tells a missing permission from a missing recogniser', () async {
    expect(await engine.prepare(), SpeechReadiness.ready);

    speech
      ..initialized = false
      ..available = false;
    expect(await engine.prepare(), SpeechReadiness.unavailable);
    speech.allowed = false;
    expect(await engine.prepare(), SpeechReadiness.permissionDenied);
  });

  test('reports the words, and returns the final ones after stopping', () {
    fakeAsync((time) {
      listen(time);
      speech.words('why is');
      engine.stop();
      final words = result();
      time.flushMicrotasks();
      expect(speech.micOn, isFalse);
      expect(words(), isNull);

      speech.words('Why is the sky blue', isFinal: true);
      time.flushMicrotasks();
      expect(words(), 'Why is the sky blue');
      expect(events, ['words why is', 'words Why is the sky blue']);
      expect(time.pendingTimers, isEmpty);
    });
  });

  test('settles for the last words when no final ones come', () {
    fakeAsync((time) {
      listen(time);
      speech.words('why is');
      engine.stop();
      final words = result();
      time.elapse(const Duration(milliseconds: 1500));
      expect(words(), 'why is');
    });
  });

  test('an empty final result does not lose the words', () {
    fakeAsync((time) {
      listen(time);
      speech.words('why is');
      speech.words('', isFinal: true);
      final words = result();
      time.flushMicrotasks();
      expect(words(), 'why is');
    });
  });

  test('reports once that the recogniser ended by itself', () {
    fakeAsync((time) {
      listen(time);
      speech.statusListener!('notListening');
      speech.statusListener!('done');
      time.elapse(const Duration(seconds: 1));
      expect(events, ['stopped']);
    });
  });

  test('an error right after the end, as on iOS, is an error', () {
    fakeAsync((time) {
      listen(time);
      speech.statusListener!('done');
      speech.error('error_network');
      time.elapse(const Duration(seconds: 1));
      expect(events, ['error error_network']);
    });
  });

  test('not understanding anything is a normal end', () {
    fakeAsync((time) {
      listen(time);
      speech.error('error_no_match');
      expect(events, ['stopped']);
    });
  });

  test('fails to start when the microphone does not open', () {
    fakeAsync((time) {
      speech.opens = false;
      engine.prepare();
      Object? error;
      engine.start(record()).catchError((Object e) => error = e);
      time.elapse(const Duration(seconds: 1));
      expect(error, isA<StateError>());
    });
  });

  test('cancelling does not wait for a microphone that does not open', () {
    fakeAsync((time) {
      speech.opens = false;
      engine.prepare();
      var ended = false;
      engine
          .start(record())
          .catchError((Object _) {})
          .whenComplete(() => ended = true);
      time.flushMicrotasks();
      engine.cancel();
      time.flushMicrotasks();
      expect(ended, isTrue);
      expect(time.pendingTimers, isEmpty);
    });
  });

  test('cancelling closes the microphone and reports nothing more', () {
    fakeAsync((time) {
      listen(time);
      engine.cancel();
      speech
        ..words('late')
        ..error('error_client');
      speech.statusListener!('done');
      time.elapse(const Duration(seconds: 1));
      expect(speech.micOn, isFalse);
      expect(events, isEmpty);
    });
  });

  test('late news about the last session does not end the next one', () {
    fakeAsync((time) {
      listen(time);
      engine.cancel();
      speech.opens = false;
      engine.start(record('second '));
      time.flushMicrotasks();
      speech.statusListener!('notListening');
      speech.statusListener!('listening');
      time.elapse(const Duration(seconds: 2));
      expect(events, isEmpty);
    });
  });

  test('a second engine on the shared plugin gets the reports', () {
    fakeAsync((time) {
      listen(time);
      engine.cancel();
      engine = DeviceVoiceEngine(speech: speech);
      engine.prepare();
      time.flushMicrotasks();
      engine.start(record('second '));
      time.flushMicrotasks();
      speech.statusListener!('done');
      time.elapse(const Duration(seconds: 1));
      expect(events, ['second stopped']);
    });
  });

  group('on iOS', () {
    late bool microphone;
    late List<Locale> phoneLanguages;

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      microphone = false;
      phoneLanguages = const [Locale('en', 'US')];
      engine = DeviceVoiceEngine(
        speech: speech,
        askForMicrophone: () async => microphone,
        languages: () => phoneLanguages,
      );
    });
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('notices that only the microphone is not allowed', () async {
      speech.allowed = false;
      expect(await engine.prepare(), SpeechReadiness.permissionDenied);

      // Asked for just now, and allowed.
      microphone = true;
      expect(await engine.prepare(), SpeechReadiness.ready);
    });

    Future<List<String?>> listenedIn() async {
      speech.listenedIn.clear();
      await engine.prepare();
      await engine.start(record());
      await engine.cancel();
      return speech.listenedIn;
    }

    test('listens in the first language of the phone it knows', () async {
      speech.languages = ['en-GB', 'en_US', 'hi-IN', 'zh-CN'];

      phoneLanguages = const [Locale('hi', 'IN'), Locale('en', 'IN')];
      expect(await listenedIn(), ['hi-IN']);
      phoneLanguages = const [Locale('en', 'US')];
      expect(await listenedIn(), ['en_US']);
      phoneLanguages = const [Locale('tlh'), Locale('en', 'IN')];
      expect(await listenedIn(), ['en-GB']);
      phoneLanguages = const [
        Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
          countryCode: 'CN',
        ),
      ];
      expect(await listenedIn(), ['zh-CN']);
    });

    test('leaves the language to iOS when it knows none of them', () async {
      speech.languages = ['en-US'];
      phoneLanguages = const [Locale('tlh')];
      expect(await listenedIn(), [null]);

      // iOS lists the phone's own language also when it cannot recognise it.
      speech
        ..languages = ['pa-IN']
        ..missing = 'pa-IN';
      phoneLanguages = const [Locale('pa', 'IN')];
      expect(await listenedIn(), ['pa-IN', null]);
    });
  });
}
