import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/screens/search/voice_input_controller.dart';
import 'package:freelexity/services/voice_input/voice_engine.dart';

/// An engine whose microphone the test controls.
class FakeVoiceEngine implements VoiceEngine {
  SpeechReadiness availability = SpeechReadiness.ready;

  /// What [result] returns after a [stop], or throws.
  String words = '';
  Object? resultError;
  Object? startError;
  Object? stopError;

  /// Keep [prepare], [start], [stop] or [result] busy until completed.
  Completer<void>? prepareGate;
  Completer<void>? startGate;
  Completer<void>? stopGate;
  Completer<void>? resultGate;

  bool micOn = false;
  bool disposed = false;
  final calls = <String>[];
  late VoiceEngineEvents events;

  @override
  Future<SpeechReadiness> prepare() async {
    calls.add('prepare');
    await prepareGate?.future;
    return availability;
  }

  @override
  Future<void> start(VoiceEngineEvents events) async {
    calls.add('start');
    this.events = events;
    await startGate?.future;
    micOn = true;
    if (startError != null) throw startError!;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    await stopGate?.future;
    if (stopError != null) throw stopError!;
    micOn = false;
  }

  @override
  Future<String> result({bool silent = false}) async {
    calls.add(silent ? 'result (silent)' : 'result');
    await resultGate?.future;
    if (resultError != null) throw resultError!;
    return words;
  }

  @override
  Future<void> cancel() async {
    calls.add('cancel');
    micOn = false;
  }

  @override
  Future<void> dispose() async {
    expect(micOn, isFalse, reason: 'disposed with the microphone on');
    disposed = true;
  }
}

void main() {
  late FakeVoiceEngine device;
  late FakeVoiceEngine whisper;
  late VoiceInputController voice;
  late List<String> words;
  late List<String> finished;

  setUp(() {
    device = FakeVoiceEngine();
    whisper = FakeVoiceEngine();
    words = [];
    finished = [];
    voice = VoiceInputController(
      deviceEngine: device,
      whisperEngine: whisper,
      onWords: words.add,
      onFinished: finished.add,
    );
    // The stop button must never be missing while the microphone is on.
    voice.addListener(() {
      if (device.micOn || whisper.micOn) expect(voice.isListening, isTrue);
    });
  });

  /// Runs [body] on a clock that only moves with [FakeAsync.elapse].
  void timed(void Function(FakeAsync time) body) => fakeAsync((time) {
    body(time);
    time.flushMicrotasks();
    expect(time.pendingTimers, isEmpty, reason: 'left a timer running');
  });

  void startListening(FakeAsync time) {
    voice.start();
    time.flushMicrotasks();
    expect(voice.status, VoiceInputStatus.listening);
  }

  group('stops by itself', () {
    test('after 3 seconds of silence, and searches once', () {
      timed((time) {
        startListening(time);
        time.elapse(const Duration(seconds: 1));
        device.events.onWords('who owns');
        time.elapse(const Duration(milliseconds: 2900));
        device.events.onWords('who owns antarctica');
        time.elapse(const Duration(milliseconds: 2900));
        expect(voice.isListening, isTrue);
        expect(device.micOn, isTrue);

        device.words = 'Who owns Antarctica';
        time.elapse(const Duration(milliseconds: 100));

        expect(device.micOn, isFalse);
        expect(voice.status, VoiceInputStatus.idle);
        expect(words, [
          'who owns',
          'who owns antarctica',
          'Who owns Antarctica',
        ]);
        expect(finished, ['Who owns Antarctica']);
      });
    });

    test('after 5 seconds when nothing is said, without a search', () {
      timed((time) {
        startListening(time);
        time.elapse(const Duration(milliseconds: 4900));
        expect(voice.isListening, isTrue);

        time.elapse(const Duration(milliseconds: 100));

        expect(device.micOn, isFalse);
        expect(voice.status, VoiceInputStatus.idle);
        expect(voice.problem, VoiceInputProblem.nothingHeard);
        expect(finished, isEmpty);
        expect(device.calls.last, 'result (silent)');
      });
    });

    test('repeated words are not new speech', () {
      timed((time) {
        startListening(time);
        device.events.onWords('hello');
        time.elapse(const Duration(seconds: 2));
        device.events.onWords('hello');
        time.elapse(const Duration(seconds: 1));

        expect(device.micOn, isFalse);
        expect(finished, ['hello']);
      });
    });

    test('after a minute, even when the talking goes on', () {
      timed((time) {
        startListening(time);
        for (var second = 1; second < 60; second++) {
          time.elapse(const Duration(seconds: 1));
          device.events.onWords('word $second');
        }
        expect(voice.isListening, isTrue);

        time.elapse(const Duration(seconds: 1));

        expect(device.micOn, isFalse);
        expect(finished, ['word 59']);
      });
    });

    test('when the engine ends the session, and searches once', () {
      timed((time) {
        startListening(time);
        device.events.onWords('tallest building');
        device.events.onStopped();
        device.events.onStopped();
        time.elapse(const Duration(minutes: 2));

        expect(voice.status, VoiceInputStatus.idle);
        expect(finished, ['tallest building']);
        // Whatever the engine said, it is told to close the microphone.
        expect(device.calls, ['prepare', 'start', 'stop', 'result']);
      });
    });

    test('when the engine ends the session while it is still opening', () {
      timed((time) {
        device.startGate = Completer();
        voice.start();
        time.flushMicrotasks();
        device.events.onStopped();
        device.startGate!.complete();
        time.flushMicrotasks();

        expect(device.micOn, isFalse);
        expect(voice.status, VoiceInputStatus.idle);
      });
    });
  });

  group('Whisper', () {
    setUp(() => voice.useWhisper = true);

    test('stops 3 seconds after the last speech and transcribes it', () {
      timed((time) {
        startListening(time);
        expect(device.calls, isEmpty);
        for (var i = 0; i < 70; i++) {
          time.elapse(const Duration(milliseconds: 100));
          whisper.events.onSpeech();
        }
        time.elapse(const Duration(milliseconds: 2900));
        expect(whisper.micOn, isTrue);

        whisper
          ..words = 'How do planes fly?'
          ..resultGate = Completer();
        time.elapse(const Duration(milliseconds: 100));
        expect(whisper.micOn, isFalse);
        expect(voice.isListening, isFalse);
        expect(voice.isProcessing, isTrue);

        whisper.resultGate!.complete();
        time.flushMicrotasks();
        expect(voice.status, VoiceInputStatus.idle);
        expect(words, ['How do planes fly?']);
        expect(finished, ['How do planes fly?']);
      });
    });

    test('says so when the transcription fails', () {
      timed((time) {
        startListening(time);
        whisper.events.onSpeech();
        whisper.resultError = Exception('401');
        voice.stop();
        time.flushMicrotasks();

        expect(voice.status, VoiceInputStatus.idle);
        expect(voice.problem, VoiceInputProblem.transcriptionFailed);
        expect(finished, isEmpty);
      });
    });

    test('drops the transcription when it is cancelled', () {
      timed((time) {
        startListening(time);
        whisper
          ..words = 'too late'
          ..resultGate = Completer();
        voice.stop();
        time.flushMicrotasks();
        expect(voice.isProcessing, isTrue);

        voice.cancel();
        whisper.resultGate!.complete();
        time.flushMicrotasks();

        expect(voice.status, VoiceInputStatus.idle);
        expect(words, isEmpty);
        expect(finished, isEmpty);
      });
    });
  });

  group('the stop button', () {
    test('ends the session and searches for the words', () {
      timed((time) {
        startListening(time);
        device.events.onWords('blue sky');
        voice.stop();
        time.flushMicrotasks();

        expect(device.micOn, isFalse);
        expect(finished, ['blue sky']);
      });
    });

    test('stays until the microphone is really closed', () {
      timed((time) {
        startListening(time);
        device.stopGate = Completer();
        voice.stop();
        time.elapse(const Duration(seconds: 10));
        expect(voice.isListening, isTrue);

        device.stopGate!.complete();
        time.flushMicrotasks();
        expect(voice.isListening, isFalse);
      });
    });

    test('says nothing when the user stops before talking', () {
      timed((time) {
        startListening(time);
        voice.stop();
        time.flushMicrotasks();

        expect(voice.problem, isNull);
        expect(finished, isEmpty);
      });
    });

    test('pressed twice stops and searches once', () {
      timed((time) {
        startListening(time);
        device.events.onWords('blue sky');
        voice.stop();
        voice.stop();
        time.flushMicrotasks();

        expect(device.calls.where((call) => call == 'stop'), hasLength(1));
        expect(finished, ['blue sky']);
      });
    });

    test('works while the microphone is still opening', () {
      timed((time) {
        device.startGate = Completer();
        voice.start();
        time.flushMicrotasks();
        voice.stop();
        time.flushMicrotasks();
        expect(voice.isListening, isTrue, reason: 'it is about to open');

        device.startGate!.complete();
        time.flushMicrotasks();
        expect(device.micOn, isFalse);
        expect(voice.status, VoiceInputStatus.idle);
        expect(finished, isEmpty);
      });
    });

    test('closes the microphone another way when stopping fails', () {
      timed((time) {
        startListening(time);
        device.events.onWords('blue sky');
        device.stopError = Exception('engine busy');
        voice.stop();
        time.flushMicrotasks();

        expect(device.calls, contains('cancel'));
        expect(device.micOn, isFalse);
        expect(finished, ['blue sky']);
      });
    });
  });

  group('starting', () {
    test('twice opens the microphone once', () {
      timed((time) {
        voice.start();
        voice.start();
        time.flushMicrotasks();
        voice.start();
        time.flushMicrotasks();
        expect(device.calls, ['prepare', 'start']);

        voice.cancel();
      });
    });

    test('again works after a session, and forgets the old problem', () {
      timed((time) {
        startListening(time);
        time.elapse(const Duration(seconds: 5));
        expect(voice.problem, isNotNull);

        startListening(time);
        expect(voice.problem, isNull);
        device.events.onWords('second try');
        time.elapse(const Duration(seconds: 3));
        expect(finished, ['second try']);
      });
    });

    test('without the permission says so and stays off', () {
      timed((time) {
        device.availability = SpeechReadiness.permissionDenied;
        voice.start();
        time.flushMicrotasks();

        expect(voice.status, VoiceInputStatus.idle);
        expect(voice.problem, VoiceInputProblem.permissionDenied);
        expect(device.calls, ['prepare']);

        voice.clearProblem();
        expect(voice.problem, isNull);
      });
    });

    test('without a recogniser says so', () {
      timed((time) {
        device.availability = SpeechReadiness.unavailable;
        voice.start();
        time.flushMicrotasks();

        expect(voice.status, VoiceInputStatus.idle);
        expect(voice.problem, VoiceInputProblem.unavailable);
      });
    });

    test('that fails closes the microphone', () {
      timed((time) {
        device.startError = Exception('no input');
        voice.start();
        time.flushMicrotasks();

        expect(device.micOn, isFalse);
        expect(voice.status, VoiceInputStatus.idle);
        expect(voice.problem, VoiceInputProblem.failed);
      });
    });

    test('is dropped when cancelled during the permission question', () {
      timed((time) {
        device.prepareGate = Completer();
        voice.start();
        time.flushMicrotasks();
        voice.cancel();
        expect(voice.status, VoiceInputStatus.idle);

        device.prepareGate!.complete();
        time.flushMicrotasks();
        expect(device.calls, ['prepare']);
        expect(voice.status, VoiceInputStatus.idle);
      });
    });
  });

  test('an engine error closes the microphone and does not search', () {
    timed((time) {
      startListening(time);
      device.events.onWords('half a');
      device.events.onError('error_network');
      time.flushMicrotasks();

      expect(device.micOn, isFalse);
      expect(voice.status, VoiceInputStatus.idle);
      expect(voice.problem, VoiceInputProblem.failed);
      expect(finished, isEmpty);
    });
  });

  group('cancelling', () {
    test('closes the microphone and ignores everything that comes later', () {
      timed((time) {
        startListening(time);
        device.events.onWords('one');
        final late = device.events;
        voice.cancel();
        expect(voice.isListening, isTrue, reason: 'it is still closing');
        time.flushMicrotasks();
        expect(device.micOn, isFalse);

        late.onWords('one two');
        late.onStopped();
        late.onError('error_client');
        time.elapse(const Duration(minutes: 2));

        expect(words, ['one']);
        expect(finished, isEmpty);
        expect(voice.problem, isNull);
        expect(voice.status, VoiceInputStatus.idle);

        startListening(time);
        late.onWords('one two');
        late.onSpeech();
        late.onError('error_client');
        late.onStopped();
        time.elapse(const Duration(milliseconds: 4900));
        expect(words, ['one']);
        expect(voice.status, VoiceInputStatus.listening);
        voice.cancel();
      });
    });

    test('while the microphone is closing drops the search', () {
      timed((time) {
        startListening(time);
        device.events.onWords('one');
        device.stopGate = Completer();
        voice.stop();
        time.flushMicrotasks();
        voice.cancel();
        device.stopGate!.complete();
        time.flushMicrotasks();

        expect(voice.status, VoiceInputStatus.idle);
        expect(finished, isEmpty);
      });
    });
  });

  test('disposing closes the microphone, then frees the engines', () {
    timed((time) {
      startListening(time);
      voice.dispose();
      time.flushMicrotasks();

      expect(device.micOn, isFalse);
      expect(device.disposed, isTrue);
      expect(whisper.disposed, isTrue);
      expect(finished, isEmpty);
    });
  });
}
