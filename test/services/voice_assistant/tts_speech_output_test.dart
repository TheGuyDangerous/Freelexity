import 'dart:async';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:freelexity/services/voice_assistant/tts_speech_output.dart';

/// Stands in for the flutter_tts plugin; the test fires its handlers.
class FakeFlutterTts extends Fake implements FlutterTts {
  final List<String> calls = [];
  final List<String> spoken = [];
  dynamic speakResult = 1;
  VoidCallback? onComplete;
  VoidCallback? onCancel;
  ErrorHandler? onError;

  @override
  Future<dynamic> setLanguage(String language) async {
    calls.add('language $language');
  }

  @override
  Future<dynamic> setPitch(double pitch) async {
    calls.add('pitch $pitch');
  }

  @override
  Future<dynamic> setSpeechRate(double rate) async {
    calls.add('rate $rate');
  }

  Object? voiceError;

  @override
  Future<dynamic> setVoice(Map<String, String> voice) async {
    calls.add('voice ${voice['name']} ${voice['locale']}');
    if (voiceError case final error?) throw error;
  }

  @override
  Future<dynamic> awaitSpeakCompletion(bool awaitCompletion) async {
    calls.add('await $awaitCompletion');
  }

  @override
  void setCompletionHandler(VoidCallback callback) => onComplete = callback;

  @override
  void setCancelHandler(VoidCallback callback) => onCancel = callback;

  @override
  void setErrorHandler(ErrorHandler handler) => onError = handler;

  @override
  Future<dynamic> speak(String text, {bool focus = false}) async {
    spoken.add(text);
    return speakResult;
  }

  @override
  Future<dynamic> stop() async {
    calls.add('stop');
    onCancel?.call();
    return 1;
  }
}

void main() {
  late FakeFlutterTts tts;
  late TtsSpeechOutput output;

  setUp(() {
    tts = FakeFlutterTts();
    output = TtsSpeechOutput(tts: tts);
  });

  test('sets the voice up once, like the thread screen does', () async {
    unawaited(output.speak('One.'));
    await pumpEventQueue();
    tts.onComplete!();
    unawaited(output.speak('Two.'));
    await pumpEventQueue();
    tts.onComplete!();

    expect(tts.calls.where((c) => c.startsWith('language')), [
      'language en-US',
    ]);
    expect(tts.calls, containsAll(['pitch 1.0', 'rate 0.5', 'await false']));
    expect(tts.spoken, ['One.', 'Two.']);
  });

  test('uses the voice and speed picked in Settings', () async {
    output = TtsSpeechOutput(
      tts: tts,
      voiceName: 'fr-fr-x-frd-local',
      voiceLocale: 'fr-FR',
      speechRate: 0.7,
    );

    unawaited(output.speak('Bonjour.'));
    await pumpEventQueue();

    expect(tts.calls, contains('voice fr-fr-x-frd-local fr-FR'));
    // The picked speed comes after the app's usual one.
    expect(tts.calls.lastWhere((c) => c.startsWith('rate')), 'rate 0.7');
    expect(tts.spoken, ['Bonjour.']);
  });

  test('keeps the default voice when the picked one is gone', () async {
    tts.voiceError = Exception('voice not installed');
    output = TtsSpeechOutput(
      tts: tts,
      voiceName: 'removed',
      voiceLocale: 'en-GB',
    );

    unawaited(output.speak('Hello.'));
    await pumpEventQueue();

    expect(tts.spoken, ['Hello.']);
  });

  test('keeps the default voice when none is picked', () async {
    unawaited(output.speak('Hello.'));
    await pumpEventQueue();

    expect(tts.calls.where((c) => c.startsWith('voice')), isEmpty);
  });

  test('speak completes only when the engine says it is done', () async {
    var done = false;
    final speaking = output.speak('Paris is the capital of France.');
    unawaited(speaking.then((_) => done = true));
    await pumpEventQueue();
    expect(done, isFalse);

    tts.onComplete!();
    await speaking;
    expect(done, isTrue);
  });

  test('stop ends the pending speak', () async {
    final speaking = output.speak('A long answer.');
    await pumpEventQueue();

    await output.stop();

    await expectLater(speaking, completes);
    expect(tts.calls, contains('stop'));
  });

  test('an engine error fails the speak', () async {
    final speaking = output.speak('Hello.');
    await pumpEventQueue();

    tts.onError!('synthesis error');

    await expectLater(speaking, throwsStateError);
  });

  test('a refused speak fails straight away', () async {
    tts.speakResult = 0;

    await expectLater(output.speak('Hello.'), throwsStateError);
  });

  test('blank text is not sent to the engine', () async {
    await output.speak('   ');

    expect(tts.spoken, isEmpty);
  });
}
